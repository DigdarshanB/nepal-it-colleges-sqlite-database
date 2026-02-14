PRAGMA foreign_keys = ON;

-- Drop in reverse dependency order
DROP TABLE IF EXISTS offering_program;
DROP TABLE IF EXISTS offering;
DROP TABLE IF EXISTS fee;
DROP TABLE IF EXISTS duration;
DROP TABLE IF EXISTS program;
DROP TABLE IF EXISTS college_affiliation;
DROP TABLE IF EXISTS college_location;
DROP TABLE IF EXISTS college;
DROP TABLE IF EXISTS location;
DROP TABLE IF EXISTS municipality;
DROP TABLE IF EXISTS district;
DROP TABLE IF EXISTS province;
DROP TABLE IF EXISTS affiliation;
DROP TABLE IF EXISTS program_category;
DROP TABLE IF EXISTS ownership_type;

-- Atomic lookup tables
CREATE TABLE ownership_type (
  ownership_id INTEGER PRIMARY KEY AUTOINCREMENT,
  ownership_name TEXT NOT NULL UNIQUE
);

CREATE TABLE program_category (
  category_id INTEGER PRIMARY KEY AUTOINCREMENT,
  category_name TEXT NOT NULL UNIQUE
);

CREATE TABLE affiliation (
  affiliation_id INTEGER PRIMARY KEY AUTOINCREMENT,
  affiliated_university TEXT NOT NULL UNIQUE
);

CREATE TABLE province (
  province_id INTEGER PRIMARY KEY AUTOINCREMENT,
  province_name TEXT NOT NULL UNIQUE
);

CREATE TABLE district (
  district_id INTEGER PRIMARY KEY AUTOINCREMENT,
  province_id INTEGER NOT NULL,
  district_name TEXT NOT NULL,
  UNIQUE (province_id, district_name),
  FOREIGN KEY (province_id) REFERENCES province(province_id)
);

CREATE TABLE municipality (
  municipality_id INTEGER PRIMARY KEY AUTOINCREMENT,
  district_id INTEGER NOT NULL,
  municipality_name TEXT NOT NULL,
  UNIQUE (district_id, municipality_name),
  FOREIGN KEY (district_id) REFERENCES district(district_id)
);

CREATE TABLE location (
  location_id INTEGER PRIMARY KEY AUTOINCREMENT,
  municipality_id INTEGER,
  location_text TEXT,
  FOREIGN KEY (municipality_id) REFERENCES municipality(municipality_id)
);

CREATE TABLE program (
  program_id INTEGER PRIMARY KEY AUTOINCREMENT,
  program_name TEXT NOT NULL UNIQUE
);

-- Further normalization: fees and durations as atomic facts
CREATE TABLE fee (
  fee_id INTEGER PRIMARY KEY AUTOINCREMENT,
  total_fee_npr INTEGER NOT NULL UNIQUE CHECK (total_fee_npr >= 0)
);

CREATE TABLE duration (
  duration_id INTEGER PRIMARY KEY AUTOINCREMENT,
  duration_years REAL NOT NULL CHECK (duration_years > 0),
  duration_text TEXT,
  UNIQUE (duration_years, duration_text)
);

-- College as an entity
CREATE TABLE college (
  college_id INTEGER PRIMARY KEY AUTOINCREMENT,
  institution_name TEXT NOT NULL UNIQUE,
  ownership_id INTEGER,
  FOREIGN KEY (ownership_id) REFERENCES ownership_type(ownership_id)
);

-- 5NF-style: represent independent relationships as separate tables
CREATE TABLE college_affiliation (
  college_id INTEGER NOT NULL,
  affiliation_id INTEGER NOT NULL,
  PRIMARY KEY (college_id, affiliation_id),
  FOREIGN KEY (college_id) REFERENCES college(college_id) ON DELETE CASCADE,
  FOREIGN KEY (affiliation_id) REFERENCES affiliation(affiliation_id)
);

CREATE TABLE college_location (
  college_id INTEGER NOT NULL,
  location_id INTEGER NOT NULL,
  PRIMARY KEY (college_id, location_id),
  FOREIGN KEY (college_id) REFERENCES college(college_id) ON DELETE CASCADE,
  FOREIGN KEY (location_id) REFERENCES location(location_id)
);

-- One offering record per dataset row (fee + duration + category context)
CREATE TABLE offering (
  offering_id INTEGER PRIMARY KEY AUTOINCREMENT,
  college_id INTEGER NOT NULL,
  category_id INTEGER,
  duration_id INTEGER,
  fee_id INTEGER,
  FOREIGN KEY (college_id) REFERENCES college(college_id) ON DELETE CASCADE,
  FOREIGN KEY (category_id) REFERENCES program_category(category_id),
  FOREIGN KEY (duration_id) REFERENCES duration(duration_id),
  FOREIGN KEY (fee_id) REFERENCES fee(fee_id)
);

-- Many-to-many: programs listed for an offering
CREATE TABLE offering_program (
  offering_id INTEGER NOT NULL,
  program_id INTEGER NOT NULL,
  PRIMARY KEY (offering_id, program_id),
  FOREIGN KEY (offering_id) REFERENCES offering(offering_id) ON DELETE CASCADE,
  FOREIGN KEY (program_id) REFERENCES program(program_id)
);

-- Indexes
CREATE INDEX idx_college_ownership ON college(ownership_id);
CREATE INDEX idx_offering_category ON offering(category_id);
CREATE INDEX idx_offering_fee ON offering(fee_id);

-- Analyst-friendly view (no manual JOINs needed)
DROP VIEW IF EXISTS v_offerings;
CREATE VIEW v_offerings AS
SELECT
  c.institution_name,
  ot.ownership_name AS ownership,
  a.affiliated_university,
  pc.category_name AS program_category,
  du.duration_years,
  f.total_fee_npr,
  p.province_name AS province,
  d.district_name AS district,
  m.municipality_name AS municipality,
  l.location_text AS location,
  GROUP_CONCAT(pr.program_name, '; ') AS programs_offered
FROM offering o
JOIN college c ON o.college_id = c.college_id
LEFT JOIN ownership_type ot ON c.ownership_id = ot.ownership_id
LEFT JOIN college_affiliation ca ON c.college_id = ca.college_id
LEFT JOIN affiliation a ON ca.affiliation_id = a.affiliation_id
LEFT JOIN college_location cl ON c.college_id = cl.college_id
LEFT JOIN location l ON cl.location_id = l.location_id
LEFT JOIN municipality m ON l.municipality_id = m.municipality_id
LEFT JOIN district d ON m.district_id = d.district_id
LEFT JOIN province p ON d.province_id = p.province_id
LEFT JOIN program_category pc ON o.category_id = pc.category_id
LEFT JOIN duration du ON o.duration_id = du.duration_id
LEFT JOIN fee f ON o.fee_id = f.fee_id
LEFT JOIN offering_program op ON o.offering_id = op.offering_id
LEFT JOIN program pr ON op.program_id = pr.program_id
GROUP BY o.offering_id;
