library(dplyr)
library(ggplot2)
library(ggpubr)

meas_df <- read.csv("C:/Users/timot/Downloads/XYT/XYT/Hoechst/Individual 16bit Tifs/Corrected Nuclei/Stretch_10_15_26_NuclearMeasurementsMaskObjects.csv")

meas_df_filtered <- meas_df %>%
  group_by(ImageNumber) %>%
  arrange(Location_Center_X, .by_group = TRUE) %>%
  mutate(
    time = 1.735 * (ImageNumber - 1),
    Nucleus = if_else(
      row_number() == 1,
      "Left Nucleus",
      "Right Nucleus"
    ),
    Area_um2 = AreaShape_Area*0.0225,
    x_um = Location_Center_X*.15,
    y_um = Location_Center_Y*.15
  ) %>%
  ungroup()

displacement_df <- meas_df_filtered %>%
  group_by(Nucleus) %>%
  arrange(ImageNumber, .by_group = TRUE) %>%
  mutate(
    x_initial = first(x_um),
    y_initial = first(y_um),
    dx_um = x_um - x_initial,
    dy_um = y_um - y_initial,
    Displacement_um = sqrt(dx_um^2 + dy_um^2)
  )

distance_df <- meas_df_filtered %>%
  group_by(ImageNumber) %>%
  arrange(Location_Center_X, .by_group = TRUE) %>%
  summarise(
    time = first(time),
    x_left = first(Location_Center_X),
    y_left = first(Location_Center_Y),

    x_right = last(Location_Center_X),
    y_right = last(Location_Center_Y),

    .groups = "drop"
  ) %>%
  mutate(
    Distance_um = sqrt(
      (x_right - x_left)^2 +
        (y_right - y_left)^2
    ) * 0.15
  )

colors <- c("Left Nucleus" = "#D894F5", "Right Nucleus" = "#75E686")

DispVsTimePlot <- ggplot(
  data = displacement_df,
  aes(
    x = time,
    y = dx_um*-1,
    color = Nucleus,
    group = Nucleus
  )
) + geom_line(aes(color = Nucleus), linewidth = 3, alpha = 0.9) +
  geom_point(color = "#000000", shape = 21, size = 3, stroke = 1) +
  labs(
  x = "Time (s)",
  y = expression("Displacement (" * mu * "m)"),
  ) +
  theme_bw() + theme(
  legend.title = element_blank(),
  legend.position = "top",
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
  panel.grid.minor = element_blank()) + scale_color_manual(values = colors)

DistVsTimePlot <- ggplot(
  data = distance_df,
  aes(
    x = time,
    y = Distance_um,
  )
) + geom_line(color = "#343deb", linewidth = 3, alpha = 0.9) +
  geom_point(color = "#000000", shape = 21, size = 3, stroke = 1) +
  labs(
  x = "Time (s)",
  y = expression("Nuclei-Nuclei Centroid Distance (" * mu * "m)"),
  ) +
  theme_bw() + theme(
  legend.title = element_blank(),
  legend.position = "top",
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

AreaVsTimePlot <- ggplot(
  data = meas_df_filtered,
  aes(
    x = time,
    y = Area_um2,
    color = Nucleus,
    group = Nucleus
  )
) + geom_line(aes(color = Nucleus), linewidth = 3, alpha = 0.9) +
  geom_point(color = "#000000", shape = 21, size = 3, stroke = 1) +
  labs(
  x = "Time (s)",
  y = expression("Area (" * mu^2 * "m)"),
  ) +
  scale_color_manual(values = colors) +
  theme_bw() + theme(
  legend.title = element_blank(),
  legend.position = "top",
  legend.text = element_text(
    size = 12,
    color = "black",
    face = "bold"),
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

plotLegend <- get_legend(AreaVsTimePlot)

ggsave(
  filename = "Legend.tif",
  plot = plotLegend,
  dpi = 300,
  path = "C:/Users/timot/OneDrive - Michigan State University/Shortcuts/IQ - Yang Lab - General/Group manuscripts/02-Conference/BMES 2026/Tim/Poster"
)

ggsave(
  filename = "Stretch10_15_26_AreaVsTime.tif",
  plot = AreaVsTimePlot,
  dpi = 300,
  path = "C:/Users/timot/OneDrive - Michigan State University/Shortcuts/IQ - Yang Lab - General/Group manuscripts/02-Conference/BMES 2026/Tim/Poster"
)

ggsave(
  filename = "Stretch10_15_26_DistVsTime.tif",
  plot = DistVsTimePlot,
  dpi = 300,
  path = "C:/Users/timot/OneDrive - Michigan State University/Shortcuts/IQ - Yang Lab - General/Group manuscripts/02-Conference/BMES 2026/Tim/Poster"
)

ggsave(
  filename = "Stretch10_15_26_DispVsTime.tif",
  plot = DispVsTimePlot,
  dpi = 300,
  path = "C:/Users/timot/OneDrive - Michigan State University/Shortcuts/IQ - Yang Lab - General/Group manuscripts/02-Conference/BMES 2026/Tim/Poster"
)