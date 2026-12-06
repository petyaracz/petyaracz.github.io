# -- head -- #

library(tidyverse) # adatkezelés
library(osmdata) # OpenStreetMap Overpass lekérdezések
library(sf) # poligonok

dir.create('dat', showWarnings = FALSE) # feldolgozott adatok mappája

# -- fetch -- #

bb = c(18.90, 47.36, 19.15, 47.63) # nyugat, dél, kelet, észak: a térkép kivágása ráhagyással

q = opq(bbox = bb, timeout = 120) |> # Overpass lekérdezés a dobozra
  add_osm_feature(key = 'water', value = 'river') # folyófelületek; a Duna natural=water, water=river multipoligon

# a fő Overpass szerver gyakran túlterhelt (HTTP 502/504), ezért tükörszerverekre is próbálkozunk
urls = c(
  'https://overpass-api.de/api/interpreter', # fő szerver
  'https://overpass.private.coffee/api/interpreter', # tükör
  'https://maps.mail.ru/osm/tools/overpass/api/interpreter' # tükör
)

w = NULL # még nincs eredmény
for (u in urls){
  set_overpass_url(u) # osmdata erre a szerverre kérdez
  w = tryCatch(osmdata_sf(q), error = \(e) {message('nem ment: ', u, ': ', conditionMessage(e)); NULL}) # letöltés sf-be, hiba esetén NULL
  if (!is.null(w)) break # az első válaszoló szervernél megállunk
}
if (is.null(w)) stop('egyik Overpass szerver sem válaszolt; később újra') # semmi nem jött

# -- clean -- #

water = bind_rows( # a folyók sima poligonként és multipoligonként is jöhetnek
  select(w$osm_polygons, geometry), # sima poligonok
  select(w$osm_multipolygons, geometry) # multipoligonok, pl. lyukként kivágott szigetekkel
) |>
  st_make_valid() |> # az OSM-poligonok nem mindig érvényesek
  st_union() |> # egy alakzat, hogy az átfedő darabok ne duplázódjanak
  st_crop(xmin = bb[1], ymin = bb[2], xmax = bb[3], ymax = bb[4]) |> # a dobozon kívüli folyó le
  st_cast('POLYGON') # soronként egy poligon, hogy a gyűrűket számozni lehessen

# sima koordináták, hogy az animáció geom_polygonnal rajzolhassa
d = st_coordinates(water) |> # X, Y, L1 = gyűrű a poligonon belül (1 = külső, a többi sziget), L2 = poligon
  as_tibble() |> # tibble
  select(lon = X, lat = Y, ring = L1, poly = L2) # beszédesebb nevek

write_tsv(d, 'dat/danube.tsv') # az animate.R és a build_mask.R olvassa
