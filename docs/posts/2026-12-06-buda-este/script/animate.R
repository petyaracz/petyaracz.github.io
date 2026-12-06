# -- head -- #

library(tidyverse) # adatkezelés és ábrák
library(tidytransit) # GTFS beolvasás
library(gganimate) # animáció a ggplotból
library(sf) # pont a poligonban teszt a pesti maszkhoz

sf_use_s2(FALSE) # városi léptékben a síkgeometria lon/lat koordinátákon is jó, és itt sokkal gyorsabb

set.seed(1337) # házi alapértelmezés; itt semmi sem véletlen
dir.create('viz', showWarnings = FALSE) # kimeneti mappa

# -- par -- #

t_start = 17 * 3600 # az ablak kezdete, másodperc éjfél után (17:00)
t_end = 25 * 3600 # az ablak vége, másodperc éjfél után (másnap 01:00)
t_step = 15 # másodperc két képkocka között; 24 fps mellett a videó egy másodperce hat perc
frames = seq(t_start, t_end, by = t_step) # képkockák időpontjai másodpercben
lon_lim = c(18.920, 19.084) # kivágás nyugatról keletre: Buda nyugati széle (Pesthidegkút, Budakeszi út) a Duna pesti partjáig
lat_lim = c(47.375, 47.610) # kivágás délről északra: Nagytétény és Békásmegyer között, azaz egész Buda

# -- fun -- #

# a GTFS-időpontok 24:00 után is folytatódhatnak, ezért kézzel bontjuk őket
toSeconds = function(x){
  if (!is.character(x)) return(as.numeric(x)) # a tidytransit lehet, hogy már hms-sé alakította
  p = str_split_fixed(x, ':', 3) # óra, perc, másodperc
  return(as.numeric(p[, 1]) * 3600 + as.numeric(p[, 2]) * 60 + as.numeric(p[, 3])) # másodperc éjfél után
}

# egy járat által a nyomvonalon megtett út minden képkockánál (NA, ha a járat épp nem közlekedik)
tripDistance = function(stops, frames){
  x = c(rbind(stops$arr, stops$dep)) # érkezési és indulási idők felváltva, megállósorrendben
  y = c(rbind(stops$dist, stops$dist)) # érkezés és indulás között a jármű áll
  return(approx(x = x, y = y, xout = frames, ties = mean)$y) # megállók között lineáris; a járaton kívül NA
}

# nyomvonal menti távolságból koordináta
shapeXY = function(shape, dist){
  lon = approx(x = shape$dist, y = shape$lon, xout = dist, ties = mean, rule = 2)$y # hosszúság a nyomvonalon
  lat = approx(x = shape$dist, y = shape$lat, xout = dist, ties = mean, rule = 2)$y # szélesség a nyomvonalon
  return(tibble(lon = lon, lat = lat)) # távolságonként egy sor
}

# egy hex szín sötétebb árnyalata, ugyanazzal a színezettel
darken = function(hex, f = .6){
  m = col2rgb(hex) * f # vörös, zöld, kék a fekete felé
  return(rgb(m[1, ], m[2, ], m[3, ], maxColorValue = 255)) # vissza hexbe
}

# -- read -- #

gtfs = read_gtfs('raw/budapest_gtfs.zip') # a BKK menetrendje, a fetch_gtfs.R-ből

# a menetrend első szerdája, mint tipikus hétköznap
service_date = gtfs$.$dates_services |> # melyik service_id melyik napon jár; a read_gtfs építi
  distinct(date) |> # dátumonként egy sor
  filter(wday(date, week_start = 1) == 3) |> # csak szerdák
  pull(date) |> # vektorként
  min() # a legkorábbi

# az éjfél utáni járatok bármelyik naphoz tartozhatnak (25:10-ként előző nap, vagy 01:10-ként másnap; a BKK az utóbbit használja), ezért a szomszédos napok is kellenek
services = gtfs$.$dates_services |> # melyik service_id melyik napon jár
  filter(date %in% (service_date + -1:1)) |> # a választott nap és a két szomszédja
  mutate(offset = as.numeric(date - service_date) * 24 * 3600) |> # minden nap ideje a választott nap órájára tolva
  select(service_id, offset) # ami a járatokhoz kell

# -- trips -- #

trips = gtfs$trips |> # minden járat
  inner_join(services, by = 'service_id', relationship = 'many-to-many') |> # a három nap valamelyikén jár; ami több napon, az többször, eltérő eltolással
  inner_join(gtfs$routes, by = 'route_id') |> # közlekedési mód és szín; minden járatnak van vonala
  mutate(
    run = paste(trip_id, offset), # egy járat egy napon
    colour = paste0('#', route_color), # a BKK saját vonalszínei hexben
    colour = if_else(route_short_name == 'H5', '#8fe07a', colour), # a szentendrei HÉV szerelvényei világoszöldek, hogy látsszanak a sötétzöld pályán
    colour = if_else(colour == '#000000', '#d9d9d9', colour), # az éjszakai buszok a BKK-nál feketék, ami a sötét térképen láthatatlan, ezért világosszürkék
    metro = route_type == 1 # a metrót máshogy rajzoljuk
  ) |>
  select(run, trip_id, offset, shape_id, route_type, route_short_name, colour, metro) # ami később kell

st = gtfs$stop_times |> # minden járat minden megállója
  inner_join(select(trips, run, trip_id, offset), by = 'trip_id', relationship = 'many-to-many') |> # járatnaponként egy példány
  mutate(
    arr = toSeconds(arrival_time) + offset, # érkezés másodpercben a választott nap éjfélétől
    dep = toSeconds(departure_time) + offset, # indulás másodpercben a választott nap éjfélétől
    dist = shape_dist_traveled # a megálló távolsága a nyomvonal elejétől
  ) |>
  arrange(run, stop_sequence) |> # megállók menetrendi sorrendben
  filter(min(dep) <= t_end, max(arr) >= t_start, .by = run) |> # ami átfed az ablakkal
  select(run, arr, dep, dist) # ami a tripDistance-nek kell

# -- positions -- #

shapes = gtfs$shapes |> # minden vonalváltozat nyomvonala
  filter(shape_id %in% trips$shape_id) |> # csak a választott napokéi
  arrange(shape_id, shape_pt_sequence) |> # pontok rajzolási sorrendben
  select(shape_id, lon = shape_pt_lon, lat = shape_pt_lat, dist = shape_dist_traveled) # rövid nevek

pos = st |>
  nest(.by = run, .key = 'stops') |> # járatnaponként egy sor
  inner_join(trips, by = 'run') |> # nyomvonal, mód és szín
  mutate(
    t = list(frames), # minden képkocka minden járathoz
    dist = map(stops, \(stops) tripDistance(stops, frames)) # megtett út minden képkockánál
  ) |>
  select(-stops) |> # erre már nincs szükség
  unnest(c(t, dist)) |> # járatonként és képkockánként egy sor
  filter(!is.na(dist)) |> # ahol a járat épp nem közlekedik, az ki
  nest(.by = shape_id, .key = 'veh') |> # járművek nyomvonal szerint
  inner_join(nest(shapes, .by = shape_id, .key = 'shape'), by = 'shape_id') |> # nyomvonalpontok hozzá
  mutate(xy = map2(veh, shape, \(veh, shape) bind_cols(veh, shapeXY(shape, veh$dist)))) |> # koordináták
  select(shape_id, xy) |> # az eredmény
  unnest(xy) |> # járművenként és képkockánként egy sor
  mutate(clock = factor(format(hms::hms(t %% 86400)), levels = format(hms::hms(frames %% 86400)))) |> # képkocka felirata, éjfél után körbefordul; a szinteket a képkockákból vesszük, mert a megjelenés sorrendje nem időrend
  arrange(t) |> # képkockák időrendben
  filter(between(lon, lon_lim[1] - .01, lon_lim[2] + .01), between(lat, lat_lim[1] - .01, lat_lim[2] + .01)) # a kivágáson belül, ráhagyással, hogy a pontok ne ugorjanak elő a szélén

network = shapes |> # háttér: maga a hálózat
  filter(shape_id %in% pos$shape_id) # csak az ablakban járó vonalak

network_metro = network |> # metróvonalak a szürke hálózat fölött
  inner_join(distinct(trips, shape_id, colour, metro), by = 'shape_id') |> # vonalszín nyomvonalanként; egy nyomvonal egy vonalhoz tartozik
  filter(metro) |> # csak metró
  mutate(colour = darken(colour)) # a pálya sötétebb, hogy a szerelvények teljes színben kiüssenek

network_tram = network |> # villamosvonalak keskeny sávként a metró alatt
  inner_join(distinct(trips, shape_id, colour, route_type), by = 'shape_id') |> # vonalszín és mód nyomvonalanként
  filter(route_type == 0) |> # csak villamos
  mutate(colour = darken(colour)) # sötétebb sárga, hogy a villamosok kiüssenek

network_hev = network |> # szentendrei HÉV, vastagságban a villamos és a metró között, mint a BKK hálózati térképein
  inner_join(distinct(trips, shape_id, route_short_name), by = 'shape_id') |> # vonalnév nyomvonalanként
  filter(route_short_name == 'H5') |> # Batthyány tér-Szentendre; az FH5 pótlóbusz, az kimarad
  mutate(colour = '#1d5a35') # sötétzöld

danube = read_tsv('dat/danube.tsv', show_col_types = FALSE) # a Duna körvonala, a fetch_danube.R-ből
pest = read_tsv('dat/pest_mask.tsv', show_col_types = FALSE) # minden szárazföld, kivéve Budát, a build_mask.R-ből

hill = readRDS('dat/hillshade.rds') # domborzatárnyékolás, a build_hillshade.R-ből
shade = .08 + .6 * (hill$hs - sin(hill$alt * pi / 180)) # sík terep = .08, a háttér szürkéje; a megvilágított lejtő világosabb, az árnyékos sötétebb
relief = as.raster(matrix(grey(pmin(pmax(shade, 0), 1)), nrow(hill$hs))) # szürkeárnyalatos kép, érvényes értékekre vágva

pest_sf = pest |>
  nest(.by = poly) |> # soronként egy poligon
  mutate(geometry = map(data, \(p) st_polygon(map(split(p, p$ring), \(r) as.matrix(r[, c('lon', 'lat')]))))) |> # gyűrűkből poligon
  pull(geometry) |> # poligonok listája
  st_sfc(crs = 4326) # geometria lon/lat-ban

in_pest = st_as_sf(pos, coords = c('lon', 'lat'), crs = 4326) |> # járműpozíciók pontként
  st_intersects(pest_sf) |> # melyik maszkpoligonba esik, ha bármelyikbe
  lengths() > 0 # TRUE, ha valamelyikbe

pos = filter(pos, !in_pest) # a pesti járművek ki, hogy a pesti rakparton futók ne lógjanak bele a Dunába

# -- viz -- #

p0 = ggplot() +
  annotation_raster(relief, xmin = hill$lon[1], xmax = hill$lon[2], ymin = hill$lat[1], ymax = hill$lat[2], interpolate = TRUE) + # domborzat, legalul
  geom_polygon(data = danube, aes(lon, lat, group = poly, subgroup = ring), fill = '#16283d') + # Duna; a subgroup kivágja a szigeteket
  geom_path(data = network, aes(lon, lat, group = shape_id), colour = 'grey30', linewidth = .25) + # hálózat
  geom_path(data = network_tram, aes(lon, lat, group = shape_id, colour = colour), linewidth = .45) + # villamos, vékony
  geom_path(data = network_hev, aes(lon, lat, group = shape_id, colour = colour), linewidth = .8) + # HÉV, középvastag
  geom_path(data = network_metro, aes(lon, lat, group = shape_id, colour = colour), linewidth = 1.4) + # metró, a legvastagabb
  scale_colour_identity() + # a színek már hex kódok
  coord_quickmap(xlim = lon_lim, ylim = lat_lim, expand = FALSE) + # kivágás; a vonalakat levágja, nem dobja el
  theme_bw() + # házi téma, lent besötétítve
  theme(
    plot.background = element_rect(fill = 'grey8', colour = NA), # sötét keret
    panel.background = element_rect(fill = 'grey8'), # sötét térkép
    panel.border = element_blank(), # nincs keretvonal
    panel.grid = element_blank(), # nincs lon/lat rács
    plot.title = element_text(colour = 'grey90'), # világos cím
    axis.title = element_blank(), axis.text = element_blank(), axis.ticks = element_blank() # nincsenek tengelyek
  )

# járművek két rétegben: a metró nagyobb és alul, a felszíni járművek felül
drawVehicles = function(d){
  return(list(
    geom_point(data = filter(d, metro), aes(lon, lat, colour = colour), size = 2.2), # metrószerelvények
    geom_point(data = filter(d, !metro), aes(lon, lat, colour = colour), size = 1), # busz, villamos, troli, HÉV
    geom_polygon(data = pest, aes(lon, lat, group = poly, subgroup = ring), fill = 'grey8') # maszk legfelül: Pest, Csepel és a szigetek háttérszínben, hogy csak Buda látsszon
  ))
}

# a járműrétegeket külön adjuk hozzá: a ggplot rétegek referenciák, ha egy másolat rétegét átírod, az eredeti is változik
p1 = p0 + drawVehicles(pos) # minden képkocka, az animációhoz

# állókép 17:30-kor, házi felbontásban
p2 = p0 +
  drawVehicles(filter(pos, t == 17.5 * 3600)) + # járművek csak 17:30-kor
  labs(title = paste('Buda', service_date, '17:30')) # cím dátummal és idővel
ggsave('viz/buda_1730.png', p2, width = 4.8, height = 10, dpi = 900, bg = 'grey8') # a bg kitölti a rögzített képarány miatt maradó sávot

# animáció: a pozíciók előre kiszámolva, a transition_manual csak lépteti a képkockákat
a1 = p1 +
  labs(title = paste('Buda', service_date, '{current_frame}')) + # óra a címben
  transition_manual(clock) # óraállásonként egy képkocka

g1 = animate(a1, nframes = length(frames), fps = 24, width = 960, height = 2040, res = 180, bg = 'grey8', renderer = av_renderer()) # 1921 képkocka 24 fps-sel = 80 mp; a res a szélességgel arányos, így a jelek mérete marad; értékadás, hogy az Rscript ne próbálja megjeleníteni
anim_save('viz/buda_1700_0100.mp4', g1) # a videó mentése
