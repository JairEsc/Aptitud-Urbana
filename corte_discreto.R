"accesibilidad_5.tif" |> raster()->acces_5
acces_5 |> hist()
acces_5_simple=acces_5
##Cortes discretos
#0-0.1
#0.1-.4
#.4-.6
#.6-.9
#.9-1
cortes=quantile(x = acces_5_simple |> getValues(),c(0,.1,.4,.6,.9,1),na.rm=T)
cortes
plot(acces_5)
acces_5_simple <- cut(
  x = acces_5,
  breaks = cortes,
  include.lowest = TRUE,
  right = T 
)
plot(acces_5_simple)


num_clases <- length(cortes)-1  # 20
etiquetas_intervalo <- character(num_clases)

# Redondeamos los cortes para que las etiquetas sean limpias
cortes_redondeados <- round(cortes, 2)

for (i in 1:num_clases) {
  lower <- cortes_redondeados[i]
  upper <- cortes_redondeados[i + 1]
  
  if (i == num_clases) {
    etiquetas_intervalo[i] <- paste0("[", lower, ", ", upper, "]")
  } else {
    etiquetas_intervalo[i] <- paste0("[", lower, ", ", upper, ")")
  }
}


poligonos_accesibilidad <- rasterToPolygons(
  x = acces_5_simple |> raster::aggregate(fact=5)
  ,
  dissolve = TRUE #
) |> st_as_sf()

class_col_name <- names(poligonos_accesibilidad)[1]

poligonos_accesibilidad$Intervalo_Valor <- etiquetas_intervalo[poligonos_accesibilidad[[class_col_name]]]

# Opcional: Renombrar la columna del ID de la clase para mayor claridad
names(poligonos_accesibilidad)[1] <- "Clase_ID"

# Resultado: 'poligonos_accesibilidad' es un SpatialPolygonsDataFrame
# donde cada polígono (disuelto) tiene las columnas 'Clase_ID' y 'Intervalo_Valor'.

# Ejemplo de los atributos resultantes:
poligonos_accesibilidad |>  st_geometry() |> plot()
poligonos_accesibilidad_casted=poligonos_accesibilidad|> st_cast("POLYGON") |> st_as_sf()
poligonos_accesibilidad_c_mun=st_intersection(((poligonos_accesibilidad_casted)) |> st_transform(st_crs("EPSG:4326")),municipios)

poligonos_accesibilidad_casted$cve_mun=poligonos_accesibilidad_c_mun |> sapply(\(z){
  z[[1]][1]
})
