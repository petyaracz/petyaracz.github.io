# -- head -- #

library(tidyverse) # reading, wrangling, writing

# -- fun -- #

# turn the leading roman numeral of a district label ("VII. kerület") into an integer
romanToInteger = function(label) {
  label |> # e.g. "VII. kerület"
    str_extract('^[IVX]+') |> # keep the leading numeral
    as.roman() |> # base R roman class
    as.integer() # 7
}

# -- districts -- #

# numerals, common names and river side for the 23 districts
districts = tibble(
  district = 1:23, # district number, the join key throughout
  roman = as.character(as.roman(1:23)), # numeral as used on Budapest street signs
  name = c('Budavár', '', 'Óbuda-Békásmegyer', 'Újpest', 'Belváros-Lipótváros', 'Terézváros', 'Erzsébetváros', 'Józsefváros', 'Ferencváros', 'Kőbánya', 'Újbuda', 'Hegyvidék', '', 'Zugló', '', '', 'Rákosmente', 'Pestszentlőrinc-Pestszentimre', 'Kispest', 'Pesterzsébet', 'Csepel', 'Budafok-Tétény', 'Soroksár') # II, XIII, XV and XVI have no single common name
) |>
  mutate(
    side = if_else(district %in% c(1, 2, 3, 11, 12, 22), 'Buda', 'Pest'), # XXI (Csepel island) counted with Pest
    label = if_else(name == '', str_c(roman, '. kerület'), str_c(roman, '. ', name)) # display name for tooltips
  )

# -- census 2022: households -- #

households = read_delim('ksh-census2022-WBH002-unpivot.csv', delim = ';', col_types = cols(TERUL_GEO5 = 'c')) |> # area codes as text to keep leading zeros
  filter(str_length(TERUL_GEO5) == 3) |> # 3-digit district codes; the 5-digit KSH settlement ids duplicate them
  mutate(district = as.integer(TERUL_GEO5)) |> # "007" -> 7
  pivot_wider(id_cols = district, names_from = TEL_H_ADAT, values_from = OBS_VALUE) |> # one row per district
  transmute(
    district, # key
    households = HJC_TSH, # all households
    mean_household_size = (H1 + 2 * H2 + 3 * H3 + 4 * H4 + 5 * H5 + 6 * HGE6) / HJC_TSH, # 6+ counted as 6, so a slight underestimate; the median is only ever 1 or 2
    one_person_share = H1 / HJC_TSH, # single-person households
    rent_share = RENT / HJC_TSH, # renting households; OWN + RENT + OTH = all
    own_share = OWN / HJC_TSH # owner-occupied households
  )

# -- census 2022: persons -- #

persons = read_delim('ksh-census2022-WBS003-unpivot.csv', delim = ';', col_types = cols(TERUL_GEO5 = 'c')) |> # same layout as the household table
  filter(str_length(TERUL_GEO5) == 3) |> # drop the duplicate settlement-id rows
  mutate(district = as.integer(TERUL_GEO5)) |> # "007" -> 7
  pivot_wider(id_cols = district, names_from = TEL_SZ_ADAT, values_from = OBS_VALUE) |> # one row per district
  transmute(
    district, # key
    population = EMP + UNE + INACE + INACI + LT_MWA, # the activity categories sum to the total population
    unemployment_rate = UNE / (EMP + UNE), # unemployed over the labour force
    degree_share = LISK5 / (population - LT_MWA), # degree holders among those aged 15 and over
    under15_share = LT_MWA / population # below minimum working age
  )

# -- wages 2025 (KSH via HVG) -- #

median_wage = read_csv('data-qMVau.csv', col_types = cols(.default = 'c')) |> # chart export with empty padding columns; read all as text
  select(label = 1, median_wage = 2) |> # area name and the 2025 value
  filter(str_detect(label, 'kerület')) |> # the 23 Budapest districts; járások follow
  transmute(district = romanToInteger(label), median_wage = as.numeric(median_wage)) # Ft per month, net

# -- Inside Airbnb listings -- #

airbnb = read_csv('listings.csv', show_col_types = F) |> # one row per listing
  mutate(district = romanToInteger(neighbourhood)) |> # "VII. kerület" -> 7
  summarise(
    .by = district, # per district
    listings = n(), # all listings
    priced = sum(!is.na(price)), # listings with a nightly price
    median_price = median(price, na.rm = T), # Ft per night; median because a few listings ask millions
    entire_share = mean(room_type == 'Entire home/apt'), # whole flats rather than rooms
    active_entire = sum(room_type == 'Entire home/apt' & coalesce(number_of_reviews_ltm, 0) > 0), # whole flats with a review in the last 12 months
    multi_host_share = mean(calculated_host_listings_count > 1) # listings whose host runs more than one
  )

# -- join -- #

d = districts |> # 23 rows
  inner_join(households, by = 'district') |> # census households
  inner_join(persons, by = 'district') |> # census persons
  inner_join(median_wage, by = 'district') |> # KSH median wage
  inner_join(airbnb, by = 'district') |> # Inside Airbnb
  mutate(
    night_share = median_price / median_wage, # one night at the median listing as a share of the monthly median wage
    listings_per_1000_households = 1000 * listings / households # Airbnb density
  )

stopifnot(nrow(d) == 23) # every source covers every district

dir.create('dat', showWarnings = F) # output folder
write_tsv(d, 'dat/districts.tsv') # one row per district
