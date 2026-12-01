install.packages(c("httr", "jsonlite"))
library(httr)
library(jsonlite)

# URL de l'API (exemple générique)
# Téléchargement complet de la base
url_stable <- "https://www.data.gouv.fr/api/1/datasets/r/ad4bb2f6-0f40-46d2-a636-8d2604532f74"
# Utilisation d'un swagger pour récupérer quelques éléments
rid <- "ad4bb2f6-0f40-46d2-a636-8d2604532f74"
swagger <- paste0("https://tabular-api.data.gouv.fr/api/resources/",rid,"/data/")

# Requête GET
res <- GET(swagger, query = list(page = 1, page_size = 100)) # Status : 503 = panne de serveur, réessayer plus tard

# Vérifier le statut (200 = OK)
if (status_code(res) == 200) {
  # Convertir le contenu JSON en liste R
  # data_json <- fromJSON(content(res, "text", encoding = "UTF-8"))
  # 
  
  # Si les données sont dans un tableau, les extraire
  # (Cela dépend de la structure de l'API)
  mon_dataset <- data_json$resources[[1]]$data 
}
