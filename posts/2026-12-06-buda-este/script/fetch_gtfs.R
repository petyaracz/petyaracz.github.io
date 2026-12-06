# -- head -- #

dir.create('raw', showWarnings = FALSE) # nyers adatok mappája
options(timeout = 600) # a fájl kb. 66 MB, az alapértelmezett 60 másodperc kevés lehet

# -- fetch -- #

download.file( # a BKK menetrendje GTFS formátumban
  'https://go.bkk.hu/api/static/v1/public-gtfs/budapest_gtfs.zip', # nyilvános link, kulcs nem kell
  'raw/budapest_gtfs.zip', # helyi másolat
  mode = 'wb' # bináris letöltés
)
