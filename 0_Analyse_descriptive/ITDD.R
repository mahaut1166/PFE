# INDICATEURS TERRITORIAUX DE DEVELOPPEMENT DURABLE (ITDD)
# La base est à téléchargée au format parquet à ce lien
# https://www.insee.fr/fr/statistiques/4505239#consulter
# Il faut récuperer ODD_DEP.parquet et le mettre dans 0_BDD

#install.packages("arrow")
library(arrow)
library(ggplot2)
library(tidyr)

ITDD <- read_parquet("0_BDD/ODD_DEP.parquet")
summary(ITDD)
# Toutes les variables de la BDD
unique(ITDD$variable)

# Ceux que l'on garde :
# i075 : Part des logements en situation de sur-occupation
# i085 : Part des logements selon le type de logement, en %
# i096 : Nombre de degrés-jours unifiés (DJU) de chauffage et évolution sur 10 ans du nombre de DJU (%)
# i127a : Économies d'énergie des logements individuels et des logements collectifs, en MWh : • par année depuis 2016 • cumulées de 2016 à 20aa (20aa : dernière année disponible) 
# i127b : Surface du parc résidentiel (individuel et collectif) de l’année 20aa, en m² 
# i127c : Économies d’énergie des logements individuels et des logements collectifs rapportées à la surface du parc résidentiel de l’année 20aa, en MWh pour 100 m² : • pour l’année 20aa • cumulées de 2016 à 20aa.
var_select <- c("i075",
                "i085",
                "i096",
                "i127a",
                "i127b",
                "i127c")

ITDD <- ITDD %>%
  filter(no_indic %in% var_select)%>%
  select(where(~ !all(is.na(.x)))) # Supprime toutes les colonnes où il n'y a que des NA

summary(ITDD)

# Graphiques ##############################################################
#Choix du departement pour observation de la série longue
dep = "30"
ggplot(ITDD%>%
         filter(no_indic == "i075"& variable=="taux_lgmt_suroccupes")%>%
         mutate(est_mon_dep = codgeo == dep),
       aes(x = reorder(codgeo, -A2022), y = A2022, fill = est_mon_dep)) +
  geom_col(color = "black") +
  scale_fill_manual(values = c("TRUE" = "darkblue", "FALSE" = "hotpink"), guide = "none") +
  theme_minimal() +
  labs(title = "Taux de logements suroccupés selon le département (2022)",
       x = "Département",
       y = "Taux de logements suroccupés (%)") +
  theme(axis.text.x = element_text(angle = 90, vjust = 0.5, hjust = 1, size = 8))

ggplot(ITDD%>%
         filter(no_indic == "i085"& variable=="part_log"& sous_champ=="res_princ")%>%
         mutate(est_mon_dep = codgeo == dep),
       aes(x = reorder(codgeo, -A2022), y = A2022, fill = est_mon_dep)) +
  geom_col(color = "black") +
  scale_fill_manual(values = c("TRUE" = "darkblue", "FALSE" = "hotpink"), guide = "none") +
  theme_minimal() +
  labs(title = "Part de logements en résidence principal selon le département (2022)",
       x = "Département",
       y = "Taux de logements en résidence principal (%)") +
  theme(axis.text.x = element_text(angle = 90, vjust = 0.5, hjust = 1, size = 8))

ggplot(ITDD%>%
         filter(no_indic == "i085"& variable=="part_log"& sous_champ=="res_sec")%>%
         mutate(est_mon_dep = codgeo == dep),
       aes(x = reorder(codgeo, -A2022), y = A2022, fill = est_mon_dep)) +
  geom_col(color = "black") +
  scale_fill_manual(values = c("TRUE" = "darkblue", "FALSE" = "hotpink"), guide = "none") +
  theme_minimal() +
  labs(title = "Part de logements en résidence secondaire selon le département (2022)",
       x = "Département",
       y = "Taux de logements en résidence secondaire (%)") +
  theme(axis.text.x = element_text(angle = 90, vjust = 0.5, hjust = 1, size = 8))

ggplot(ITDD%>%
         filter(no_indic == "i085"& variable=="part_log"& sous_champ=="vac") %>%
          mutate(est_mon_dep = codgeo == dep),
       aes(x = reorder(codgeo, -A2022), y = A2022, fill = est_mon_dep)) +
  geom_col(color = "black") +
  scale_fill_manual(values = c("TRUE" = "darkblue", "FALSE" = "hotpink"), guide = "none") +
  theme_minimal() +
  labs(title = "Part de logements vacants selon le département (2022)",
       x = "Département",
       y = "Taux de logements vacants (%)") +
  theme(axis.text.x = element_text(angle = 90, vjust = 0.5, hjust = 1, size = 8))    

ggplot(ITDD%>%
         filter(no_indic == "i096"&
                  variable=="climat_dju_nb"& 
                  sous_champ=="dix_sept"&
                  codgeo == dep)%>%
         pivot_longer(
                    cols = starts_with("A"), 
                    names_to = "Annee", 
                    values_to = "Valeur"
                  ) %>%
          mutate(Annee = as.numeric(gsub("A", "", Annee))),
  aes(x = Annee, y = Valeur)) +
  geom_line(color = "hotpink", size = 1.2) +      # La ligne
  geom_point(color = "black", size = 2) +         # Les points
  theme_minimal() +
  labs(
    title = paste0("Évolution des DJU (moyennes des températures<17°C) - Département ",dep),
    x = "Année",
    y = "Nombre de DJU"
  ) +
  # On indique à ggplot de montrer toutes les années (sinon il peut en sauter)
  scale_x_continuous(breaks = seq(1996, 2022, by = 2)) 

ggplot(ITDD%>%
         filter(no_indic == "i127c"& variable=="eco_surf_cum"& sous_champ=="tot")%>%
         mutate(est_mon_dep = codgeo == dep),
       aes(x = reorder(codgeo, -A2021), y = A2021, fill = est_mon_dep)) +
  geom_col(color = "black") +
  scale_fill_manual(values = c("TRUE" = "lightgreen", "FALSE" = "darkgreen"), guide = "none") +
  theme_minimal() +
  labs(title = "Économies d’énergie rapportées à la surface du parc résidentiel (2016 - 2021)",
       x = "Département",
       y = "Economie en MWh pour 100 m²") +
  theme(axis.text.x = element_text(angle = 90, vjust = 0.5, hjust = 1, size = 8))
