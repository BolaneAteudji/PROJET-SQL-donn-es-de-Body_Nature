-- =============================================
-- Body Nature : base de donnees commerciale
-- Modelisation Merise, implementation SQLite
-- =============================================

-- Suppression des tables existantes (si necessaire)
DROP TABLE IF EXISTS Facture;
DROP TABLE IF EXISTS Contenir;
DROP TABLE IF EXISTS Commande;
DROP TABLE IF EXISTS Produit;
DROP TABLE IF EXISTS Conseiller;
DROP TABLE IF EXISTS Client;

-- Table Client
CREATE TABLE Client (
    ID_Client INTEGER PRIMARY KEY AUTOINCREMENT,
    Nom_Client TEXT NOT NULL,
    Prenom_Client TEXT NOT NULL,
    Adresse_Client TEXT,
    Ville_Client TEXT,
    Code_Postal TEXT NOT NULL,
    Email TEXT NOT NULL UNIQUE,
    Telephone TEXT
);

-- Table Conseiller
CREATE TABLE Conseiller (
    ID_Conseiller INTEGER PRIMARY KEY AUTOINCREMENT,
    Nom_Conseiller TEXT NOT NULL,
    Prenom_Conseiller TEXT NOT NULL
);

-- Table Produit
CREATE TABLE Produit (
    ID_Produit INTEGER PRIMARY KEY AUTOINCREMENT,
    Nom_Produit TEXT NOT NULL,
    Infos_Produit TEXT,
    Prix_Unitaire REAL NOT NULL CHECK (Prix_Unitaire > 0),
    Quantite_Stock INTEGER NOT NULL CHECK (Quantite_Stock >= 0),
    Type_Produit TEXT NOT NULL CHECK (Type_Produit IN ('Entretien', 'Cosmetique', 'Bien-etre'))
);

-- Table Commande
CREATE TABLE Commande (
    ID_Commande INTEGER PRIMARY KEY AUTOINCREMENT,
    Date_Commande DATE NOT NULL,
    Date_Livraison DATE,
    Statut_Commande TEXT NOT NULL CHECK (Statut_Commande IN ('En attente', 'En cours', 'Livree', 'Annulee')),
    ID_Client INTEGER NOT NULL,
    ID_Conseiller INTEGER NOT NULL,
    FOREIGN KEY (ID_Client) REFERENCES Client(ID_Client),
    FOREIGN KEY (ID_Conseiller) REFERENCES Conseiller(ID_Conseiller)
);

-- Table Contenir (association Commande <-> Produit)
CREATE TABLE Contenir (
    ID_Commande INTEGER,
    ID_Produit INTEGER,
    Quantite_Commandee INTEGER NOT NULL CHECK (Quantite_Commandee > 0),
    PRIMARY KEY (ID_Commande, ID_Produit),
    FOREIGN KEY (ID_Commande) REFERENCES Commande(ID_Commande),
    FOREIGN KEY (ID_Produit) REFERENCES Produit(ID_Produit)
);

-- Table Facture
CREATE TABLE Facture (
    ID_Facture INTEGER PRIMARY KEY AUTOINCREMENT,
    ID_Commande INTEGER NOT NULL UNIQUE,
    Date_Facture DATE NOT NULL,
    Prix_Total REAL NOT NULL CHECK (Prix_Total >= 0),
    FOREIGN KEY (ID_Commande) REFERENCES Commande(ID_Commande)
);

-- =============================================
-- Jeu de donnees (fictif)
-- =============================================

INSERT INTO Client (Nom_Client, Prenom_Client, Adresse_Client, Ville_Client, Code_Postal, Email, Telephone)
VALUES
('MARTIN', 'Claire', '15 Rue des Lilas', 'Marseille', '13006', 'client1@example.com', '+33600000001'),
('LOUK', 'Kevin', '45 Rue Saint-Sebastien', 'Marseille', '13006', 'client2@example.com', '+33600000002'),
('EVEILLARD', 'Jules', '12 Rue Paradis', 'Nice', '06000', 'client3@example.com', '+33600000003'),
('BUSIDAN', 'Thibault', '78 Bd de la Blancarde', 'Marseille', '13004', 'client4@example.com', '+33600000004'),
('NIMAGA', 'Bourama', '23 Rue Vernier', 'Nice', '06300', 'client5@example.com', '+33600000005');

INSERT INTO Conseiller (Nom_Conseiller, Prenom_Conseiller)
VALUES
('MOQUEREAU', 'Jean'),
('DUPONT', 'Marie'),
('MARTIN', 'Pierre');

INSERT INTO Produit (Nom_Produit, Infos_Produit, Prix_Unitaire, Quantite_Stock, Type_Produit)
VALUES
('Gel Douche Concentre', 'Gel douche concentre a diluer, concentration x3', 9.95, 90, 'Cosmetique'),
('Shampoing Bio', 'Shampoing pour cheveux secs et normaux', 12.99, 75, 'Cosmetique'),
('Nettoyant Multi-Surfaces', 'Nettoyant ecologique pour toutes les surfaces', 8.99, 60, 'Entretien'),
('Huile Essentielle Lavande', 'Huile essentielle de lavande pour relaxation', 14.99, 50, 'Bien-etre'),
('Creme Hydratante', 'Creme hydratante pour peaux sensibles', 16.99, 45, 'Cosmetique');

INSERT INTO Commande (Date_Commande, Date_Livraison, Statut_Commande, ID_Client, ID_Conseiller)
VALUES
('2025-10-15', '2025-10-20', 'Livree', 1, 1),
('2025-10-16', '2025-10-22', 'En cours', 2, 2),
('2025-10-17', '2025-10-23', 'En attente', 3, 3),
('2025-10-18', '2025-10-24', 'En cours', 4, 1),
('2025-10-19', '2025-10-25', 'En attente', 5, 2);

INSERT INTO Contenir (ID_Commande, ID_Produit, Quantite_Commandee)
VALUES
(1, 1, 2),
(1, 2, 1),
(2, 3, 3),
(2, 1, 1),
(3, 4, 2),
(4, 5, 1),
(4, 2, 2),
(5, 1, 1),
(5, 3, 2);

-- Prix_Total calcule a partir des lignes de commande
INSERT INTO Facture (ID_Commande, Date_Facture, Prix_Total)
VALUES
(1, '2025-10-20', 32.89),
(2, '2025-10-22', 36.92);

-- =============================================
-- Requetes d'analyse
-- =============================================

-- R1 : commandes d'un client, avec son conseiller
SELECT c.ID_Commande, c.Date_Commande, co.Nom_Conseiller, co.Prenom_Conseiller, c.Statut_Commande
FROM Commande c
JOIN Conseiller co ON c.ID_Conseiller = co.ID_Conseiller
WHERE c.ID_Client = 1;

-- R2 : disponibilite du stock pour une commande
SELECT p.Nom_Produit, co.Quantite_Commandee, p.Quantite_Stock,
       (p.Quantite_Stock - co.Quantite_Commandee) AS Stock_Restant
FROM Contenir co
JOIN Produit p ON co.ID_Produit = p.ID_Produit
WHERE co.ID_Commande = 1;

-- R3 : montant total d'une commande
SELECT c.ID_Commande, SUM(p.Prix_Unitaire * co.Quantite_Commandee) AS Montant_Total
FROM Commande c
JOIN Contenir co ON c.ID_Commande = co.ID_Commande
JOIN Produit p ON co.ID_Produit = p.ID_Produit
WHERE c.ID_Commande = 1
GROUP BY c.ID_Commande;

-- R4 : produits les plus vendus
SELECT p.Nom_Produit, SUM(co.Quantite_Commandee) AS Quantite_Totale
FROM Contenir co
JOIN Produit p ON co.ID_Produit = p.ID_Produit
GROUP BY p.Nom_Produit
ORDER BY Quantite_Totale DESC;

-- R5 : produits jamais vendus
SELECT p.ID_Produit, p.Nom_Produit
FROM Produit p
WHERE p.ID_Produit NOT IN (SELECT DISTINCT ID_Produit FROM Contenir);
