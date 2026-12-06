# -- head -- #

library(tidyverse) # adatkezelés
library(png) # a terepcsempék beolvasása

# -- par -- #

z = 13 # nagyítási szint, mint a fetch_dem.R-ben
az = 315 # fény északnyugatról, a térképészeti konvenció szerint
alt = 45 # fény 45 fokkal a horizont fölött
exag = 2 # kétszeres függőleges torzítás, hogy a szelídebb budai lejtők is látsszanak

# -- fun -- #

# web mercator csempesor -> szélesség és vissza (lásd az OSM slippy map wikit)
y2lat = function(y, z){
  return(atan(sinh(pi * (1 - 2 * y / 2^z))) * 180 / pi) # szélesség fokban
}
lat2y = function(lat, z){
  r = lat * pi / 180 # radián
  return((1 - log(tan(r) + 1 / cos(r)) / pi) / 2 * 2^z) # csempesor, törtszám
}

# magasság méterben egy terrarium csempéből
readTile = function(file){
  a = readPNG(file) * 255 # magasság x szélesség x 3, vissza 0-255 közé
  return(a[, , 1] * 256 + a[, , 2] + a[, , 3] / 256 - 32768) # terrarium dekódolás
}

# -- mosaic -- #

tiles = tibble(file = list.files('raw/dem', pattern = paste0('^', z, '_'), full.names = TRUE)) |> # letöltött csempék
  mutate(
    x = as.integer(str_split_i(basename(file), '_', 2)), # csempeoszlop a fájlnévből
    y = as.integer(str_remove(str_split_i(basename(file), '_', 3), '.png')) # csempesor a fájlnévből
  )

x0 = min(tiles$x) # legnyugatibb csempeoszlop
y0 = min(tiles$y) # legészakibb csempesor
nx = max(tiles$x) - x0 + 1 # csempék vízszintesen
ny = max(tiles$y) - y0 + 1 # csempék függőlegesen

elev = matrix(NA_real_, ny * 256, nx * 256) # sorok északról délre, oszlopok nyugatról keletre
for (i in seq_len(nrow(tiles))){
  r = (tiles$y[i] - y0) * 256 + 1:256 # a csempe sorai
  k = (tiles$x[i] - x0) * 256 + 1:256 # a csempe oszlopai
  elev[r, k] = readTile(tiles$file[i]) # beillesztés
}

# -- reproject rows -- #

# a mercator sorok nem egyenletesek szélességben; átmintavételezzük őket, hogy a kép sima lon/lat rácsra kerülhessen
lat_n = y2lat(y0, z) # a mozaik északi széle
lat_s = y2lat(y0 + ny, z) # a mozaik déli széle
lat_out = seq(lat_n, lat_s, length.out = nrow(elev)) # egyenletes kimeneti sorok északról délre
src = pmin(pmax(round((lat2y(lat_out, z) - y0) * 256 + .5), 1), nrow(elev)) # minden kimeneti sorhoz a legközelebbi forrássor
elev = elev[src, ] # átmintavételezve

lon_w = x0 / 2^z * 360 - 180 # a mozaik nyugati széle
lon_e = (x0 + nx) / 2^z * 360 - 180 # a mozaik keleti széle

# -- hillshade -- #

m = nrow(elev) # sorok
n = ncol(elev) # oszlopok
dx = (lon_e - lon_w) / n * 111320 * cos(mean(c(lat_n, lat_s)) * pi / 180) # cellaszélesség méterben
dy = (lat_n - lat_s) / m * 111320 # cellamagasság méterben

ze = elev * exag # torzított magasság
dzdx = (ze[, c(2:n, n)] - ze[, c(1, 1:(n - 1))]) / (2 * dx) # kelet-nyugati lejtés, kelet felé pozitív
dzdy = (ze[c(1, 1:(m - 1)), ] - ze[c(2:m, m), ]) / (2 * dy) # észak-déli lejtés, észak felé pozitív (az 1. sor északon van)

len = sqrt(dzdx^2 + dzdy^2 + 1) # a felületi normális (-dzdx, -dzdy, 1) hossza
lx = sin(az * pi / 180) * cos(alt * pi / 180) # fényvektor, keleti komponens
ly = cos(az * pi / 180) * cos(alt * pi / 180) # fényvektor, északi komponens
lz = sin(alt * pi / 180) # fényvektor, függőleges komponens

hs = pmax((-dzdx * lx - dzdy * ly + lz) / len, 0) # a normális és a fény szögének koszinusza; sík terep = sin(alt)
hs = matrix(hs, m, n) # a pmax elhagyja a dimenziókat

# -- write -- #

saveRDS(list(hs = hs, elev = elev, lon = c(lon_w, lon_e), lat = c(lat_s, lat_n), alt = alt), 'dat/hillshade.rds') # az animate.R olvassa
