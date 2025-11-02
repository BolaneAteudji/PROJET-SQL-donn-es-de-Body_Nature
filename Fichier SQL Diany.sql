-- =============================================
-- Création des tables
-- =============================================

-- Suppression des tables existantes (si nécessaire)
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
    Téléphone TEXT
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
    Quantité_Stock INTEGER NOT NULL CHECK (Quantité_Stock >= 0),
    Type_Produit TEXT NOT NULL CHECK (Type_Produit IN ('Entretien', 'Cosmétique', 'Bien-être'))
);

-- Table Commande
CREATE TABLE Commande (
    ID_Commande INTEGER PRIMARY KEY AUTOINCREMENT,
    Date_Commande DATE NOT NULL,
    Date_Livraison DATE,
    Statut_Commande TEXT NOT NULL CHECK (Statut_Commande IN ('En attente', 'En cours', 'Livrée', 'Annulée')),
    ID_Client INTEGER NOT NULL,
    ID_Conseiller INTEGER NOT NULL,
    FOREIGN KEY (ID_Client) REFERENCES Client(ID_Client),
    FOREIGN KEY (ID_Conseiller) REFERENCES Conseiller(ID_Conseiller)
);

-- Table Contenir
CREATE TABLE Contenir (
    ID_Commande INTEGER,
    ID_Produit INTEGER,
    Quantité_Commandée INTEGER NOT NULL CHECK (Quantité_Commandée > 0),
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
-- Insertion des données
-- =============================================

-- Insertion des clients
INSERT INTO Client (Nom_Client, Prenom_Client, Adresse_Client, Ville_Client, Code_Postal, Email, Téléphone)
VALUES
('ATEUDJI', 'Diany', '133 Av de la Timone', 'Marseille', '13006', 'dianyateudji@arobatgmail.com', '+33612345678'),
('LOUK', 'Kevin', '45 Rue Saint-Sébastien', 'Marseille', '13006', 'kevinlouk@arobatgmail.com', '+33623456789'),
('EVEILLARD', 'Jules', '12 Rue Paradis', 'Nice', '06000', 'juleseveillard@arobatgmail.com', '+33634567890'),
('BUSIDAN', 'Thibault', '78 Bd de la Blancarde', 'Marseille', '13004', 'thibaultbusidan@arobatgmail.com', '+33645678901'),
('NIMAGA', 'Bourama', '23 Rue Vernier', 'Nice', '06300', 'bouramanimaga@arobatgmail.com', '+33656789012');

-- Insertion des conseillers
INSERT INTO Conseiller (Nom_Conseiller, Prenom_Conseiller)
VALUES
('MOQUEREAU', 'Jean'),
('DUPONT', 'Marie'),
('MARTIN', 'Pierre');

-- Insertion des produits
INSERT INTO Produit (Nom_Produit, Infos_Produit, Prix_Unitaire, Quantité_Stock, Type_Produit)
VALUES
('Gel Douche Concentré', 'Gel douche concentré à diluer, concentration x3', 9.95, 90, 'Cosmétique'),
('Shampoing Bio', 'Shampoing pour cheveux secs et normaux', 12.99, 75, 'Cosmétique'),
('Nettoyant Multi-Surfaces', 'Nettoyant écologique pour toutes les surfaces', 8.99, 60, 'Entretien'),
('Huile Essentielle Lavande', 'Huile essentielle de lavande pour relaxation', 14.99, 50, 'Bien-être'),
('Crème Hydratante', 'Crème hydratante pour peaux sensibles', 16.99, 45, 'Cosmétique');

-- Insertion des commandes
INSERT INTO Commande (Date_Commande, Date_Livraison, Statut_Commande, ID_Client, ID_Conseiller)
VALUES
('2025-10-15', '2025-10-20', 'Livrée', 1, 1),
('2025-10-16', '2025-10-22', 'En cours', 2, 2),
('2025-10-17', '2025-10-23', 'En attente', 3, 3),
('2025-10-18', '2025-10-24', 'En cours', 4, 1),
('2025-10-19', '2025-10-25', 'En attente', 5, 2);

-- Insertion des lignes de commande (Contenir)
INSERT INTO Contenir (ID_Commande, ID_Produit, Quantité_Commandée)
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

-- Insertion des factures
INSERT INTO Facture (ID_Commande, Date_Facture, Prix_Total)
VALUES
(1, '2025-10-20', 45.93),
(2, '2025-10-22', 42.94);

-- =============================================
--  Requêtes SQL Intéressantes
-- =============================================
SELECT * FROM Client;
SELECT * FROM Produit;
SELECT * FROM Commande;
SELECT * FROM Contenir;
SELECT * FROM Facture;



-- Requête 1: Lister les commandes d'un client spécifique

SELECT c.ID_Commande, c.Date_Commande, co.Nom_Conseiller, co.Prenom_Conseiller, c.Statut_Commande
FROM Commande c
JOIN Conseiller co ON c.ID_Conseiller = co.ID_Conseiller
WHERE c.ID_Client = 1;

-- Requête 2: Vérifier la disponibilité des produits pour une commande

SELECT p.Nom_Produit, co.Quantité_Commandée, p.Quantité_Stock,
       (p.Quantité_Stock - co.Quantité_Commandée) AS Stock_Restant
FROM Contenir co
JOIN Produit p ON co.ID_Produit = p.ID_Produit
WHERE co.ID_Commande = 1;

-- Requête 3: Calculer le montant total d'une commande

SELECT c.ID_Commande, SUM(p.Prix_Unitaire * co.Quantité_Commandée) AS Montant_Total
FROM Commande c
JOIN Contenir co ON c.ID_Commande = co.ID_Commande
JOIN Produit p ON co.ID_Produit = p.ID_Produit
WHERE c.ID_Commande = 1
GROUP BY c.ID_Commande;

-- Requête 4: Lister les produits les plus vendus

SELECT p.Nom_Produit, SUM(co.Quantité_Commandée) AS Quantité_Totale
FROM Contenir co
JOIN Produit p ON co.ID_Produit = p.ID_Produit
GROUP BY p.Nom_Produit
ORDER BY Quantité_Totale DESC;