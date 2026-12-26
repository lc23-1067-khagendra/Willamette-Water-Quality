# Willamette River at Portland: water quality vs. Oregon standards
# Data: USGS 14211720 (Morrison Bridge "Super Monitor"), daily statistics
# Author: Khagendra Pariyar

library(dplyr)
library(tidyr)
library(ggplot2)
library(zoo)

site  <- "USGS-14211720"
years <- c("2010-01-01", "2025-12-31")


# ---- 1. Pull daily data ---------------------------------------------------
# Parameter codes: 00010 water temp (C), 00300 dissolved oxygen (mg/L), 00400 pH
# Statistic codes: 00001 max, 00002 min, 00003 mean
# Uses the saved copy if there is one, so results stay the same
if (!file.exists("raw_daily.csv")) {
  library(dataRetrieval)
  raw <- read_waterdata_daily(
    monitoring_location_id = site,
    parameter_code = c("00010", "00300", "00400"),
    statistic_id   = c("00001", "00002", "00003"),
    time           = years,
    skipGeometry   = TRUE
  )
  write.csv(raw, "raw_daily.csv", row.names = FALSE)
}

raw <- read.csv("raw_daily.csv",
                colClasses = c(parameter_code = "character", statistic_id = "character"))

wq <- raw %>%
  mutate(
    date  = as.Date(time),
    param = recode(parameter_code, "00010" = "temp", "00300" = "do", "00400" = "ph"),
    stat  = recode(statistic_id, "00001" = "max", "00002" = "min", "00003" = "mean"),
    var   = paste(param, stat, sep = "_")
  ) %>%
  select(date, var, value) %>%
  pivot_wider(names_from = var, values_from = value) %>%
  arrange(date) %>%
  mutate(year = as.integer(format(date, "%Y")),
         doy  = as.integer(format(date, "%j")))

# How complete is each series?
completeness <- wq %>%
  summarise(across(-c(date, year, doy), ~ mean(!is.na(.x)))) %>%
  pivot_longer(everything(), names_to = "series", values_to = "share_days_with_data")
print(completeness)

# ---- 2. Apply Oregon criteria ---------------------------------------------
# Temperature: 20.0 C as a 7-day average of the daily maximum (7DADM),
#   lower Willamette salmon & steelhead migration corridor (OAR 340-041-0028)
# pH: 6.5 to 8.5 for Willamette basin waters (OAR 340-041-0345)
# Dissolved oxygen: 6.5 mg/L used here as a SCREENING value only.
#   Confirm the designated-use criterion in OAR 340-041-0016 before citing.
temp_crit <- 20.0
ph_low    <- 6.5
ph_high   <- 8.5
do_screen <- 6.5

wq <- wq %>%
  mutate(temp_7dadm = rollmeanr(temp_max, k = 7, fill = NA),
         temp_exceed = temp_7dadm > temp_crit,
         ph_exceed   = ph_min < ph_low | ph_max > ph_high,
         do_low      = do_mean < do_screen)

summary_by_year <- wq %>%
  group_by(year) %>%
  summarise(
    temp_days_over_20C    = sum(temp_exceed, na.rm = TRUE),
    first_temp_exceedance = suppressWarnings(min(date[temp_exceed %in% TRUE])),
    last_temp_exceedance  = suppressWarnings(max(date[temp_exceed %in% TRUE])),
    max_7dadm_C           = suppressWarnings(max(temp_7dadm, na.rm = TRUE)),
    ph_days_outside_range = sum(ph_exceed, na.rm = TRUE),
    do_days_below_screen  = sum(do_low, na.rm = TRUE),
    days_with_temp_data   = sum(!is.na(temp_7dadm))
  )

print(summary_by_year, n = Inf)
write.csv(summary_by_year, "exceedance_summary.csv", row.names = FALSE)

# ---- 3. Figures ------------------------------------------------------------
# Fig 1: seasonal temperature curve, every year, against the 20 C criterion
fig1 <- ggplot(wq, aes(doy, temp_7dadm, group = year, colour = year)) +
  geom_line(alpha = 0.7, na.rm = TRUE) +
  geom_hline(yintercept = temp_crit, linetype = "dashed", colour = "red") +
  annotate("text", x = 20, y = temp_crit + 0.6, label = "Oregon criterion: 20 C (7DADM)",
           hjust = 0, colour = "red", size = 3.5) +
  scale_colour_viridis_c() +
  labs(title = "Willamette River at Portland: summer temperatures exceed the salmon migration criterion",
       x = "Day of year", y = "7-day avg of daily max water temp (C)", colour = "Year") +
  theme_minimal()
ggsave("fig1_temperature_vs_criterion.png", fig1, width = 9, height = 5, dpi = 200)

# Fig 2: days per year over the temperature criterion
fig2 <- ggplot(summary_by_year, aes(year, temp_days_over_20C)) +
  geom_col(fill = "steelblue") +
  labs(title = "Days per year above the 20 C temperature criterion",
       x = NULL, y = "Days") +
  theme_minimal()
ggsave("fig2_exceedance_days.png", fig2, width = 8, height = 4.5, dpi = 200)

# Fig 3: warmer water holds less oxygen
fig3 <- ggplot(wq, aes(temp_mean, do_mean)) +
  geom_point(alpha = 0.2, size = 0.8, na.rm = TRUE) +
  geom_smooth(method = "lm", se = FALSE, colour = "red", na.rm = TRUE) +
  geom_hline(yintercept = do_screen, linetype = "dashed") +
  labs(title = "Dissolved oxygen falls as water warms",
       x = "Daily mean water temp (C)", y = "Daily mean dissolved oxygen (mg/L)") +
  theme_minimal()
ggsave("fig3_do_vs_temp.png", fig3, width = 7, height = 5, dpi = 200)

# Slope of DO on temperature (association, not causation)
do_fit <- lm(do_mean ~ temp_mean, data = wq)
print(summary(do_fit))
print(fig1); print(fig2); print(fig3)
