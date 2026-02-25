-- ============================================================================
-- DATA1500 - Oblig 1: Arbeidskrav I våren 2026
-- Initialiserings-skript for PostgreSQL
-- ============================================================================

-- Opprett grunnleggende tabeller
CREATE TABLE Kunde (
    kunde_id SERIAL PRIMARY KEY,
    fornavn VARCHAR(50),
    etternavn VARCHAR(50),
    epost VARCHAR(100),
    mobilnummer VARCHAR(15)
);

CREATE TABLE Stasjon (
    stasjon_id SERIAL PRIMARY KEY,
    navn VARCHAR(100),
    adresse VARCHAR(150)
);

CREATE TABLE Sykkel (
    sykkel_id SERIAL PRIMARY KEY,
    status VARCHAR(20) CHECK (status IN ('ledig','utleid')),
    stasjon_id INT REFERENCES Stasjon(stasjon_id)
);

CREATE TABLE Lås (
    lås_id SERIAL PRIMARY KEY,
    status VARCHAR(20) CHECK (status IN ('låst','åpen')),
    sykkel_id INT UNIQUE REFERENCES Sykkel(sykkel_id)
);

CREATE TABLE Utleie (
    utleie_id SERIAL PRIMARY KEY,
    starttidspunkt TIMESTAMP,
    sluttidspunkt TIMESTAMP,
    kunde_id INT REFERENCES Kunde(kunde_id),
    sykkel_id INT REFERENCES Sykkel(sykkel_id),
    stasjon_id INT REFERENCES Stasjon(stasjon_id),
    CHECK (sluttidspunkt > starttidspunkt)
);


-- Sett inn testdata
INSERT INTO Kunde (fornavn, etternavn, epost, mobilnummer) VALUES
('Ola','Nordmann','ola@mail.no','12345678'),
('Kari','Hansen','kari@mail.no','87654321'),
('Per','Johansen','per@mail.no','11112222');

INSERT INTO Stasjon (navn, adresse) VALUES
('Sentrum','Storgata 1'),
('Majorstuen','Majorstuveien 10');

INSERT INTO Sykkel (status, stasjon_id) VALUES
('ledig',1),
('ledig',1),
('utleid',2),
('ledig',2),
('ledig',1);

INSERT INTO Lås (status, sykkel_id) VALUES
('låst',1),
('låst',2),
('åpen',3),
('låst',4),
('låst',5);

INSERT INTO Utleie (starttidspunkt, sluttidspunkt, kunde_id, sykkel_id, stasjon_id) VALUES
('2026-02-01 10:00','2026-02-01 11:00',1,3,2),
('2026-02-02 09:00','2026-02-02 10:30',2,1,1),
('2026-02-03 12:00','2026-02-03 13:00',3,2,1);


-- DBA setninger (rolle: kunde, bruker: kunde_1)
CREATE ROLE kunde;
CREATE USER kunde_1 WITH PASSWORD 'passord';
GRANT SELECT ON ALL TABLES IN SCHEMA public TO kunde;
GRANT kunde TO kunde_1;


-- Eventuelt: Opprett indekser for ytelse
CREATE INDEX idx_utleie_kunde ON Utleie(kunde_id);
CREATE INDEX idx_utleie_sykkel ON Utleie(sykkel_id);
CREATE INDEX idx_sykkel_stasjon ON Sykkel(stasjon_id);


-- Vis at initialisering er fullført (kan se i loggen fra "docker-compose log"
SELECT 'Database initialisert!' as status;