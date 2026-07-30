# Recommandations -- Programme de santé publique (Cameroun)

*De la donnée à la décision. Basé sur l'analyse de 10 000 consultations
nettoyées (sur 10 300 lignes brutes), issues de 150 établissements dans
10 régions.*

## 1. Cibler les ruptures de stock par établissement, pas par région

Le taux de rupture de stock **moyen national est de 18 %**, mais les écarts
entre régions sont faibles (15,5 % à 20,2 %) -- une politique uniquement
régionale raterait le vrai signal. Au niveau des **établissements**, l'écart
est bien plus marqué : certains centres dépassent **30 % de rupture**
(ex. Centre de Santé Urbain Ebolowa, Centre Médical Intégré Batouri).

**Action :** mettre en place un suivi mensuel des stocks **au niveau de
l'établissement** (et non de la région), avec un seuil d'alerte à 25 %, et
prioriser le réapprovisionnement des ~15 établissements identifiés comme
critiques dans le dashboard (onglet *Accès aux soins*).

## 2. Budgétiser différemment les maladies chroniques

Les maladies chroniques (**Diabète : 29,7 $**, **Tuberculose : 28,0 $**,
**Hypertension : 22,1 $**) coûtent **2 à 3 fois plus cher en moyenne** que les
maladies infectieuses courantes (Diarrhée : 8,1 $, Anémie : 10,3 $,
Paludisme : 12,1 $), alors qu'elles représentent 21,5 % des consultations.

**Action :** sanctuariser une ligne budgétaire dédiée au suivi chronique
(dépistage, traitement continu, médicaments) plutôt que de raisonner en
budget par consultation uniforme. Un patient chronique mal suivi devient un
patient d'urgence coûteux.

## 3. Réduire l'exposition financière des patients non assurés

Seuls **34,8 %** des patients disposent d'une couverture assurance, alors que
le coût moyen du traitement est identique entre assurés et non-assurés
(~17,4 $) -- l'absence d'assurance n'est pas corrélée à des soins moins chers
recherchés par les patients, mais à un renoncement potentiel à des soins plus
coûteux (biais de sélection à surveiller).

**Action :** prioriser les campagnes d'affiliation à l'assurance santé dans
les régions à plus faible taux de couverture (Nord, Sud, Adamaoua < 34 %), et
croiser ce taux avec les données de renoncement aux soins si elles deviennent
disponibles.

## 4. Fiabiliser la collecte à la source

**8 % des diagnostics**, **5 % des régions/genres/assurances** et **5 % des
coûts** étaient manquants ou incohérents à la collecte (fautes de frappe,
abréviations, casse). 300 doublons de patients ont dû être supprimés.

**Action :** standardiser la saisie dans les centres de santé avec des menus
déroulants (plutôt que du texte libre) pour `region`, `gender`,
`insurance_status`, et un contrôle de plausibilité à la saisie pour l'âge
(0-100) et le coût du traitement -- cela éliminerait la majorité du nettoyage
actuellement nécessaire en aval.

## 5. Adapter l'offre de soins à la pyramide des âges

La tranche **25-44 ans** concentre la plus forte part des consultations,
avec l'infection respiratoire et l'anémie comme diagnostics dominants selon
les tranches d'âge. La répartition par genre est équilibrée (50,5 % / 49,5 %).

**Action :** dimensionner les campagnes de prévention (respiratoire,
nutrition/anémie) sur la tranche d'âge active 25-44 ans, qui représente le
plus grand volume de patients à toucher.

## 6. Poursuivre le suivi avec le dashboard interactif

Le dashboard Shiny (`app/app.R`) permet de suivre ces indicateurs en continu,
avec filtres par région, période, diagnostic et statut d'assurance. Il doit
devenir l'outil de pilotage mensuel de l'équipe -- pas un livrable ponctuel.

**Action :** revoir ces indicateurs en comité mensuel avec le ministère de la
Santé, et ré-exécuter le pipeline (`scripts/01` à `07`) à chaque nouvel export
de données pour maintenir le dashboard à jour.

---
*Prochaine étape suggérée : collecter les données sur plusieurs années pour
détecter une éventuelle saisonnalité du Paludisme, non observable sur une
seule année civile.*
