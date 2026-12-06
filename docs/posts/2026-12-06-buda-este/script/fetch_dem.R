# -- head -- #

library(tidyverse) # crossing, pwalk

dir.create('raw/dem', showWarnings = FALSE, recursive = TRUE) # csempék mappája

# -- par -- #

z = 13 # nagyítási szint: Budapest szélességén kb. 13 m egy pixel
bb = c(18.90, 47.36, 19.15, 47.63) # nyugat, dél, kelet, észak: ugyanaz a doboz, mint a fetch_danube.R-ben

# -- fun -- #

# web mercator csempekoordináták (lásd az OSM slippy map wikit)
lon2x = function(lon, z){
  return((lon + 180) / 360 * 2^z) # csempeoszlop, törtszám
}
lat2y = function(lat, z){
  r = lat * pi / 180 # radián
  return((1 - log(tan(r) + 1 / cos(r)) / pi) / 2 * 2^z) # csempesor, törtszám; dél felé nő
}

# -- fetch -- #

# AWS Terrain Tiles, terrarium kódolás: magasság méterben = R * 256 + G + B / 256 - 32768
tiles = crossing(
  x = floor(lon2x(bb[1], z)):floor(lon2x(bb[3], z)), # csempeoszlopok nyugatról keletre
  y = floor(lat2y(bb[4], z)):floor(lat2y(bb[2], z)) # csempesorok északról délre
) |>
  mutate(
    url = paste0('https://s3.amazonaws.com/elevation-tiles-prod/terrarium/', z, '/', x, '/', y, '.png'), # forrás
    file = paste0('raw/dem/', z, '_', x, '_', y, '.png') # helyi másolat
  )

tiles |>
  filter(!file.exists(file)) |> # ami már megvan, azt nem töltjük le újra
  select(url, file) |> # ami a download.file-nak kell
  pwalk(\(url, file) download.file(url, file, mode = 'wb', quiet = TRUE)) # bináris letöltés

message(nrow(tiles), ' csempe a raw/dem mappában') # visszajelzés
