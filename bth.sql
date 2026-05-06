CREATE DATABASE sos;
USE sos;

CREATE TABLE Patients (
    Patient_ID CHAR(5) PRIMARY KEY,
    Full_Name VARCHAR(100) NOT NULL,
    Admission_Time DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Vitals_Logs (
    Log_ID INT AUTO_INCREMENT PRIMARY KEY,
    Patient_ID CHAR(5),
    Heart_Rate INT CHECK (Heart_Rate > 0),
    Blood_Pressure VARCHAR(10),
    Record_Time DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (Patient_ID) REFERENCES Patients(Patient_ID)
);

INSERT INTO Patients (Patient_ID, Full_Name) 
VALUES
('BN001','Nguyen Van A'),
('BN002','Tran Thi B'),
('BN003','Le Van C'),
('BN004','Pham Thi D'),
('BN005','Hoang Van E'),
('BN006','Nguyen Van F'),
('BN007','Tran Thi G'),
('BN008','Le Van H'),
('BN009','Pham Thi I'),
('BN010','Hoang Van K'),
('BN011','Nguyen Van L'),
('BN012','Tran Thi M'),
('BN013','Le Van N'),
('BN014','Pham Thi O'),
('BN015','Hoang Van P'),
('BN016','Nguyen Van Q'),
('BN017','Tran Thi R'),
('BN018','Le Van S'),
('BN019','Pham Thi T'),
('BN020','Hoang Van U'),
('BN021','Nguyen Van V'),
('BN022','Tran Thi W'),
('BN023','Le Van X'),
('BN024','Pham Thi Y'),
('BN025','Hoang Van Z'),
('BN026','Nguyen Van AA'),
('BN027','Tran Thi BB'),
('BN028','Le Van CC'),
('BN029','Pham Thi DD'),
('BN030','Hoang Van EE'),
('BN031','Nguyen Van FF'),
('BN032','Tran Thi GG'),
('BN033','Le Van HH'),
('BN034','Pham Thi II'),
('BN035','Hoang Van KK'),
('BN036','Nguyen Van LL'),
('BN037','Tran Thi MM'),
('BN038','Le Van NN'),
('BN039','Pham Thi OO'),
('BN040','Hoang Van PP'),
('BN041','Nguyen Van QQ'),
('BN042','Tran Thi RR'),
('BN043','Le Van SS'),
('BN044','Pham Thi TT'),
('BN045','Hoang Van UU'),
('BN046','Nguyen Van VV'),
('BN047','Tran Thi WW'),
('BN048','Le Van XX'),
('BN049','Pham Thi YY'),
('BN050','Hoang Van ZZ');

INSERT INTO Vitals_Logs (Patient_ID, Heart_Rate, Blood_Pressure) 
VALUES
('BN001',72,'120/80'),
('BN002',75,'118/79'),
('BN003',80,'130/85'),
('BN004',65,'110/70'),
('BN005',90,'140/90'),
('BN006',78,'125/82'),
('BN007',70,'115/75'),
('BN008',88,'135/88'),
('BN009',76,'122/80'),
('BN010',69,'117/76'),
('BN011',85,'138/89'),
('BN012',77,'124/81'),
('BN013',82,'132/84'),
('BN014',74,'119/78'),
('BN015',91,'145/92'),
('BN016',73,'121/80'),
('BN017',68,'112/72'),
('BN018',79,'126/83'),
('BN019',84,'137/87'),
('BN020',71,'118/77'),
('BN021',86,'139/90'),
('BN022',75,'123/80'),
('BN023',67,'111/70'),
('BN024',92,'150/95'),
('BN025',81,'128/84'),
('BN026',78,'125/82'),
('BN027',74,'120/79'),
('BN028',83,'134/86'),
('BN029',69,'116/75'),
('BN030',88,'142/91'),
('BN031',72,'121/80'),
('BN032',76,'124/82'),
('BN033',79,'127/83'),
('BN034',65,'109/70'),
('BN035',90,'145/93'),
('BN036',77,'126/82'),
('BN037',82,'133/85'),
('BN038',70,'115/74'),
('BN039',84,'136/88'),
('BN040',73,'120/79'),
('BN041',87,'140/90'),
('BN042',75,'122/80'),
('BN043',68,'113/72'),
('BN044',91,'148/94'),
('BN045',80,'129/84'),
('BN046',78,'125/82'),
('BN047',74,'119/78'),
('BN048',83,'135/87'),
('BN049',69,'116/76'),
('BN050',88,'142/90');

CREATE INDEX idx_patient_record_time 
ON Vitals_Logs (Patient_ID, Record_Time DESC);

CREATE OR REPLACE VIEW ER_Dashboard_View AS
WITH Latest_Vitals AS (
    SELECT vl.*
    FROM Vitals_Logs vl
    INNER JOIN (
        SELECT Patient_ID, MAX(Record_Time) AS Max_Time
        FROM Vitals_Logs
        GROUP BY Patient_ID
    ) latest ON vl.Patient_ID = latest.Patient_ID AND vl.Record_Time = latest.Max_Time
)

SELECT 
    p.Patient_ID,
    p.Full_Name,
    p.Admission_Time,
    COALESCE(CAST(lv.Heart_Rate AS CHAR), 'Pending') AS Heart_Rate,
    COALESCE(lv.Blood_Pressure, 'Pending') AS Blood_Pressure,
    lv.Record_Time,
    CASE 
        WHEN lv.Heart_Rate IS NULL THEN 'PENDING'
        WHEN lv.Heart_Rate > 120 OR lv.Heart_Rate < 50 THEN 'CRITICAL'
        ELSE 'STABLE'
    END AS Urgency_Level
FROM Patients p
LEFT JOIN Latest_Vitals lv ON p.Patient_ID = lv.Patient_ID;