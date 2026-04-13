📱 Checked - Système de Pointage Numérique

Checked est une solution complète de gestion de présence conçue pour moderniser le suivi des employés. L'application permet un pointage fluide, la gestion des retards avec motifs, et la génération de rapports détaillés pour les administrateurs.

✨ Fonctionnalités

👤 Pour les EmployésPointage 

- intuitif : Arrivée (Check-in) et Départ (Check-out) en un clic.
- Justification : Saisie de motifs en cas de retard ou de départ anticipé. 
- Historique : Consultation de ses propres statistiques de présence.

🔑 Pour les Administrateurs

- Tableau de Bord : Vue d'ensemble en temps réel des présents et absents.
- Gestion des rapports : Exportation des données au format PDF (prêt à imprimer) et CSV/Excel (pour la gestion).
- Détails Employés : Accès aux fiches individuelles et historique complet.

🛠️ Stack Technique

- Mobile : Flutter (Dart)
- Backend : Laravel (API REST)
- Base de données : MySQL / PostgreSQL
- Packages clés : * pdf & printing : Pour la génération de rapports.
* csv : Pour l'export de données comptables.
* intl : Pour le formatage local (Heure du Cameroun, dates en Français).
* shared_preferences : Gestion de la session et du token JWT.

🚀 Installation

Prérequis
- Flutter SDK (dernière version stable)
- Un environnement Laravel fonctionnel pour l'API

Configuration du Mobile
1. Cloner le dépôt : https://github.com/nath-hub/checked_mobile.git
2. Installer les dépendances : flutter pub get
3. Configurer l'URL de l'API (généralement dans un fichier .env ou une classe de configuration) : Dartconst String baseUrl = "https://ton-api-domaine.com/api";
4. Lancer l'application : flutter run
 
📊 Structure des Rapports

L'application génère des rapports incluant :
- Nom et Email de l'employé.
- Heures précises d'arrivée et de départ.
- Motifs (Motif d'arrivée tardive / Motif de départ).
- Statuts (Présent, Retard, Absent).
 
📝 Licence

Distribué sous la licence MIT. Voir LICENSE pour plus d'informations.
👨‍💻 Développeur

Nathalie Taffot – (https://www.linkedin.com/in/nathalie-taffot-0b6b931b4/)
Projet réalisé à : Yaoundé, Cameroun 🇨🇲 