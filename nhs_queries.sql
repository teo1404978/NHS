USE nhs_data;

-- Stored procedure

DELIMITER //

CREATE PROCEDURE GetDoctorAppointments(IN doc_id INT)
BEGIN
    SELECT 
        a.appointmentid,
        p.patientname,
        d.doctorname,
        c.clinicname,
        a.appointmentdate,
        a.appointmenttime,
        a.status
    FROM Appointment a
    INNER JOIN Patient p ON a.patientid = p.patientid
    INNER JOIN Doctor d ON a.doctorid = d.doctorid
    INNER JOIN Clinic c ON a.clinicid = c.clinicid
    WHERE a.doctorid = doc_id;
END //

DELIMITER ;

CALL GetDoctorAppointments(1001);



-- Aggregate function

SELECT
    d.doctorname,
    d.specialty,
    COUNT(a.appointmentid) AS total_appointments,
    SUM(CASE WHEN a.status='Completed' THEN 1 ELSE 0 END) AS completed,
    SUM(CASE WHEN a.status='Scheduled' THEN 1 ELSE 0 END) AS scheduled
FROM Doctor d
LEFT JOIN Appointment a
ON d.doctorid = a.doctorid
GROUP BY
    d.doctorid,
    d.doctorname,
    d.specialty
ORDER BY total_appointments DESC
LIMIT 15;


-- Join query full appointment report
SELECT 
    a.appointmentid,
    p.patientname,
    d.doctorname,
    c.clinicname,
    a.appointmentdate,
    a.appointmenttime,
    a.status
FROM Appointment a
INNER JOIN Patient p
    ON a.patientid = p.patientid
INNER JOIN Doctor d
    ON a.doctorid = d.doctorid
INNER JOIN Clinic c
    ON a.clinicid = c.clinicid;


-- Left join doctors and appointments

SELECT 
    d.doctorid,
    d.doctorname,
    a.appointmentid,
    a.appointmentdate,
    a.status
FROM Doctor d
LEFT JOIN Appointment a
    ON d.doctorid = a.doctorid;
    
    -- Trigger default appointment status
    

DELIMITER //

CREATE TRIGGER trg_default_status
BEFORE INSERT ON Appointment
FOR EACH ROW
BEGIN
    IF NEW.status IS NULL THEN
        SET NEW.status = 'Scheduled';
    END IF;
END //

DELIMITER ;

-- Test

INSERT INTO Appointment
(
    patientid,
    doctorid,
    clinicid,
    appointmentdate,
    appointmenttime,
    notes
)
VALUES
(
    101,
    1001,
    1,
    '2026-08-15',
    '09:30:00',
    'Routine health check'
);

-- Tansaction example

START TRANSACTION;

INSERT INTO Appointment (
    appointmentid,
    patientid,
    doctorid,
    clinicid,
    appointmentdate,
    appointmenttime,
    notes,
    status
)
VALUES (
    34,
    102,
    1002,
    2,
    '2026-08-20',
    '11:00:00',
    'Transaction test appointment',
    'Scheduled'
);

COMMIT;

-- Test transaction

SELECT *
FROM Appointment
WHERE appointmentid = 34;