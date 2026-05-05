CREATE DATABASE btth;
USE btth;

CREATE TABLE Patients (
    Patient_ID VARCHAR(5) PRIMARY KEY,
    Full_Name VARCHAR(100) NOT NULL,
    Admission_Time DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Vitals_Logs (
    Log_ID INT PRIMARY KEY AUTO_INCREMENT,
    Patient_ID VARCHAR(5),
    Heart_Rate INT CHECK (Heart_Rate > 0),
    Blood_Pressure VARCHAR(20),
    Record_Time DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (Patient_ID) REFERENCES Patients(Patient_ID)
);

INSERT INTO Patients (Patient_ID, Full_Name) VALUES 
('BN001', 'Nguyễn Văn An'),
('BN002', 'Trần Thị Bình'),
('BN003', 'Lê Hoàng Nam');

INSERT INTO Vitals_Logs (Patient_ID, Heart_Rate, Blood_Pressure, Record_Time) VALUES 
('BN001', 75, '120/80', '2026-05-05 08:00:00'),
('BN001', 130, '140/90', '2026-05-05 09:00:00'),
('BN002', 45, '90/60', '2026-05-05 09:15:00');

CREATE INDEX idx_patient_record ON Vitals_Logs(Patient_ID, Record_Time);

CREATE VIEW ER_Dashboard_View AS
SELECT 
    p.Patient_ID,
    p.Full_Name,
    COALESCE(CAST(v.Heart_Rate AS CHAR), 'Pending') AS Heart_Rate,
    COALESCE(v.Blood_Pressure, 'Pending') AS Blood_Pressure,
    CASE 
        WHEN v.Heart_Rate > 120 OR v.Heart_Rate < 50 THEN 'CRITICAL'
        ELSE 'STABLE'
    END AS Urgency_Level,
    v.Record_Time
FROM Patients p
LEFT JOIN Vitals_Logs v ON p.Patient_ID = v.Patient_ID
AND v.Record_Time = (
    SELECT MAX(Record_Time) 
    FROM Vitals_Logs 
    WHERE Patient_ID = p.Patient_ID
);

SELECT * FROM ER_Dashboard_View;

UPDATE ER_Dashboard_View 
SET Heart_Rate = '100' 
WHERE Patient_ID = 'BN001';

INSERT INTO ER_Dashboard_View (Patient_ID, Full_Name) 
VALUES ('BN004', 'Phạm Gia Bảo');