library(ggplot2)

results <- read.csv('C:/Users/timot/Downloads/combined_data.csv', stringsAsFactors = FALSE)

library(dplyr)

structure_names <- c(
  "100 um Ring (1x)",
  "120 um Ring (1x)",
  "100 um Half-Ring (1x)",
  "100 um Serpentine (1x)",
  "100 um Ring (3x)",
  "100 um Ring (4x)",
  "120 um Ring (3x)",
  "100 um Half-Ring (3x)",
  "100 um Serpentine (3x)")

# Assume your dataframe is named results
results <- results %>%
  mutate(grouping = case_when(
    Column == 1 ~ paste("100um_ring", Component, sep="_"),
    Column == 2 ~ paste("120um_ring", Component, sep="_"),
    Column == 3 ~ paste("100um_half_r", Component, sep="_"),
    Column == 4 ~ paste("100um_serpentine", Component, sep="_"),
    Column == 5 ~ paste("100um_3_rings", Component, sep="_"),
    Column == 6 ~ paste("100um_4_rings", Component, sep="_"),
    Column == 7 ~ paste("120um_3_rings", Component, sep="_"),
    Column == 8 ~ paste("100um_3_half_r", Component, sep="_"),
    Column == 9 ~ paste("100um_3_serpentine", Component, sep="_"),
    TRUE ~ NA_character_  # This is for cases where Column is not 1 through 9
  ))

results <- results %>%
  mutate(grouping2 = case_when(
    Column == 1 ~ paste("A"), #100um ring cantilevered,
    Column == 2 ~ paste("B"), #120um ring cantilevered,
    Column == 3 ~ paste("C"), #100um half ring cantilevered,
    Column == 4 ~ paste("D"), #100um serpentine cantilevered,
    Column == 5 ~ paste("E"), #100 um ring x3,
    Column == 6 ~ paste("F"), #100 um ring x4,
    Column == 7 ~ paste("G"), #120um ring x3,
    Column == 8 ~ paste("H"), #100um half ring x3,
    Column == 9 ~ paste("I"), #100um serpentine x3,
    TRUE ~ NA_character_  # This is for cases where Column is not 1 through 9
  ))

# Calculate the average kstifa for Component C
Cant_k <- mean(results$kstifa[results$Component == 'C'], na.rm = TRUE)

# Add sensor_k column with case-wise calculations
results <- results %>%
  mutate(sensor_k = NA_real_) %>%
  mutate(sensor_k = case_when(
    Component == 'C' ~ NA_real_,
    grouping %in% c("100um_3_half_r_N", "100um_3_rings_N", "100um_3_serpentine_N", "120um_3_rings_N") ~ kstifa / 3,
    grouping == "100um_4_rings_N" ~ kstifa / 4,
    grouping %in% c("100um_half_r_R", "100um_ring_R", "100um_serpentine_R", "120um_ring_R") ~ kstifa - Cant_k
  ))

results <- results %>%
  mutate(Configuration = case_when(
    grouping %in% c("100um_3_half_r_N", "100um_3_rings_N", "100um_3_serpentine_N", "120um_3_rings_N") ~ "x3",
    grouping == "100um_4_rings_N" ~ "x4",
    grouping %in% c("100um_half_r_R", "100um_ring_R", "100um_serpentine_R", "120um_ring_R") ~ "Cantilevered"
  ))

results$grouping2 <- factor(results$grouping2, levels = c(
  "A", "B", "C", "D", "E", "F", "G", "H", "I"
))

colors <- c("Cantilevered" = "#D894F5", "x3" = "#75E686", "x4" = "#000000")



# You can now proceed with your plotting or further analysis
library(tidyr)

# Plot
boxPlot <- ggplot(results %>% filter(!is.na(sensor_k)),
  aes(
    x = grouping2,
    y = sensor_k)) +
  geom_boxplot(
    color = "black",
    aes(fill = Configuration)) +
  labs(
    x = "Calibration Structure",
    y = "Sensor Stiffness (N/m)") +
  theme_bw() + theme(
    legend.position = "none",
    axis.text.x = element_text(
      size = 12,
      color = "black",
      face = "bold"),
    axis.text.y = element_text(
      size = 12,
      color = "black",
      face = "bold"),
    axis.title = element_text(
      size = 16,
      color = "black",
      face = "bold"),
    panel.grid.major = element_blank(),
    panel.grid.minor = element_blank())

boxPlot + scale_fill_manual(values = colors)

ggsave(
  filename = "Amir Unopt Calib Stiffness Results.tif",
  plot = get_last_plot(),
  dpi = 300,
  path = "C:/Users/timot/OneDrive/Documents/Yang Lab MSU/Conferences_Travel/BMES2026/Poster"
)
