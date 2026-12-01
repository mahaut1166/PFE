# BASE D'ADRESSE NATIONALE
# Doit télécharger 1 à 1 les bases de données en fonction du département

#install.packages(c("httr", "jsonlite"))
library(httr)
library(readr)

list_departement <- c("01", "973") # liste les départements à étudier

# Initialisation de la BDD
url <- paste0("https://adresse.data.gouv.fr/data/ban/adresses/latest/csv/adresses-",
              list_departement[1], ".csv.gz")
res <- GET(url)
if (status_code(res) == 200) {
  # Les données sont dans data_json$results
  BAN <- read_csv2(url)
} else {
  print(paste("Erreur au paquet", i, ":", status_code(res)))
}

# Ajoute les autres départements
for(i in 2:length(list_departement)){
  url <- paste0("https://adresse.data.gouv.fr/data/ban/adresses/latest/csv/adresses-",
  list_departement[i], ".csv.gz")
  res <- GET(url)
  if (status_code(res) == 200) {
    # Les données sont dans data_json$results
    temp <- read_csv2(url)
  } else {
    print(paste("Erreur au paquet", i, ":", status_code(res)))
  }
  BAN <- BAN%>%
    rbind(temp)
}
