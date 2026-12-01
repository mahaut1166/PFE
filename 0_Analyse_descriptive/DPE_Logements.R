#install.packages(c("httr", "jsonlite"))
library(httr)
#library(readr)
library(dplyr)
# BASE ADEME DES DPE

library(ggplot2)
library(forcats) # Pour la fonction fct_lump

# URL de l'API
url <- "https://data.ademe.fr/data-fair/api/v1/datasets/dpe-france/lines?size=10000"
# Requête GET
res <- GET(url)

# Vérifier le statut (200 = OK)
if (status_code(res) == 200) {
  # Les données sont dans data_json$results
  dpe_logement <- fromJSON(content(res, "text", encoding = "UTF-8"))$result
} else {
  print(paste("Erreur au paquet", i, ":", status_code(res)))
}
summary(dpe_logement)

dpe_logement <- dpe_logement%>%
  mutate(classe_consommation_energie = factor(classe_consommation_energie),
         classe_estimation_ges = factor(classe_estimation_ges),
         tr001_modele_dpe_type_libelle = factor(tr001_modele_dpe_type_libelle),
         tr002_type_batiment_description = factor(tr002_type_batiment_description))
summary(dpe_logement)

classes <- list(
  nom_methode_dpe = unique(dpe_logement$nom_methode_dpe),
  classe_consommation_energie = unique(dpe_logement$classe_consommation_energie),
  tr002_type_batiment_description = unique(dpe_logement$tr002_type_batiment_description),
  tv016_departement_code = unique(dpe_logement$tv016_departement_code)
)

# Graphiques
barplot(table(dpe_logement$tr002_type_batiment_description), 
        main = "Répartition des types de bâtiments", 
        xlab = "Type de bâtiment", 
        ylab = "Nombre de DPE",
        col = "steelblue")
barplot(table(dpe_logement$classe_consommation_energie),
        main = "Répartition des consommations en énergie",
        xlab = "Etiquette",
        ylab = "Nombre de DPE",
        col = "hotpink")

dpe_logement %>%
  count(tv016_departement_code) %>%
  mutate(dep = fct_lump(tv016_departement_code,)) %>% 
  ggplot(aes(x = "", y = n, fill = dep)) +
  geom_bar(stat = "identity", width = 1) +
  coord_polar("y", start = 0) +
  theme_void() +
  labs(title = "Répartition par département",
       fill = "Département")
# Le sample est bien diversifier en terme de département

# Pour prendre un autre sample :
json <- fromJSON(content(res, "text", encoding = "UTF-8"))
url_next <- json$`next`  
