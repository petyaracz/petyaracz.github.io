# -- head -- #

library(tidyverse) # adatkezelés
library(sf) # poligonok

sf_use_s2(FALSE) # városi léptékben a síkgeometria lon/lat koordinátákon is jó, és elkerüli a gömbi szélső eseteket

# -- river -- #

d = read_tsv('dat/danube.tsv', show_col_types = FALSE) # a Duna körvonala, a fetch_danube.R-ből

river = d |>
  nest(.by = poly) |> # soronként egy poligon
  mutate(geometry = map(data, \(p) st_polygon(map(split(p, p$ring), \(r) as.matrix(r[, c('lon', 'lat')]))))) |> # gyűrűk sorrendben: az 1-es a külső él, a többi sziget
  pull(geometry) |> # poligonok listája
  st_sfc(crs = 4326) |> # geometria lon/lat-ban
  st_union() # egy alakzat

# -- land -- #

box = st_as_sfc(st_bbox(c(xmin = 18.90, ymin = 47.361, ymax = 47.629, xmax = 19.15), crs = 4326)) # a fetch_danube.R doboza kicsit beljebb húzva: a folyó egy hajszállal a doboz széle előtt véget ér, és az a vékony földsáv összekötné Budát Pesttel

land = st_difference(box, river) |> # minden, ami nem folyó
  st_cast('POLYGON') # külön darabok: Buda, Pest, Csepel, a szigetek

buda_pt = st_sfc(st_point(c(19.047, 47.487)), crs = 4326) # a Gellért-hegy biztosan Buda

mask = land[!st_intersects(land, buda_pt, sparse = FALSE)[, 1]] |> # minden földdarab, kivéve Budát
  st_union() |> # egy alakzat
  st_cast('POLYGON') # soronként egy poligon, hogy a gyűrűket számozni lehessen

# -- write -- #

st_coordinates(mask) |> # X, Y, L1 = gyűrű a poligonon belül, L2 = poligon
  as_tibble() |> # tibble
  select(lon = X, lat = Y, ring = L1, poly = L2) |> # ugyanazok a nevek, mint a danube.tsv-ben
  write_tsv('dat/pest_mask.tsv') # az animate.R olvassa
