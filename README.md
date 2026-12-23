# Quines són les millors condicions per albirar cetacis?

[Obre la història interactiva a Canva](https://www.canva.com/design/DAHeYfNB3gY/Ab8a1dBcE2IyrPpZ8S7k2g/view?utm_content=DAHeYfNB3gY&utm_campaign=designshare&utm_medium=link2&utm_source=uniquelinks&utlId=h154b6912b1) (amb mapa i gràfics de Flourish, sense iniciar sessió).

Pràctica II de Visualització de dades (UOC) · Sol Aliart.

## Què mostra la història?

Explora en quines condicions es van detectar cetacis més sovint durant el seguiment del projecte CETUS a l'Atlàntic nord-oriental, de juliol a octubre de 2023 i de 2024. La taula analitzada conté **2.131 posicions amb esforç de seguiment actiu**, 477 de les quals amb almenys una detecció. La taxa de detecció és el percentatge de posicions amb detecció sobre el total de posicions de seguiment del grup comparat.

Les dades es van recollir al llarg de les rutes dels vaixells. Una posició sense detecció no vol dir que no hi hagués cetacis. Les diferències entre grups són descriptives: no demostren causalitat ni permeten estimar l'abundància o predir albiraments. La temperatura i la clorofil·la-a són valors mensuals de la cel·la de graella més propera, no mesures preses a bord en el moment de l'observació. L'estat de la mar (escala Douglas) i el vent (escala Beaufort) sí que provenen dels registres de seguiment.

## Fonts de dades

- **CETUS.** Correia, A. M. et al. (2022), CIIMAR, Universitat de Porto. [*CETUS: Cetacean monitoring surveys in the Eastern North Atlantic*](https://ipt.vliz.be/eurobis/resource?r=cetus_cetaceans), Marine Data Archive, via EurOBIS (Flanders Marine Institute; versió publicada el 25 de novembre de 2025). [Descarrega el Darwin Core Archive (ZIP)](https://ipt.vliz.be/eurobis/archive.do?r=cetus_cetaceans). Per a la pràctica s'han seleccionat les posicions en esforç actiu dels mesos analitzats, s'hi han incorporat les deteccions i les condicions registrades a bord i s'hi ha afegit el context ambiental mensual de NOAA.
- **Temperatura superficial del mar (°C).** [NOAA/NCEI OISST v2.1, mitjana mensual (`sst`)](https://comet.nefsc.noaa.gov/erddap/griddap/noaa_psl_2d74_d418_a6fb.html). A `rawdata/` hi ha el NetCDF utilitzat a la pràctica. Les metadades del fitxer enregistren les dates, els límits de la graella i la consulta de descàrrega original: [subconjunt OISST (NetCDF)](https://comet.nefsc.noaa.gov/erddap/griddap/noaa_psl_2d74_d418_a6fb.nc?sst%5B(2023-07-01T00:00:00Z):1:(2024-10-01T00:00:00Z)%5D%5B(32.58159):1:(41.18513)%5D%5B(331.37777):1:(351.29926)%5D).
- **Clorofil·la-a (mg/m³).** [NOAA CoastWatch, VIIRS/Suomi NPP, producte mensual (`chlor_a`)](https://oceanwatch.pifsc.noaa.gov/erddap/griddap/noaa_snpp_chla_monthly.html). Aquest enllaç és la fitxa del producte, no la consulta exacta del subconjunt original. Per repetir la preparació amb les mateixes dades, cal el NetCDF original de la pràctica, que no és al repositori.

## Reproducció en R

Obre R o RStudio amb l'arrel del repositori com a directori de treball. Instal·la els paquets si no els tens:

```r
install.packages(c("readr", "dplyr", "tidyr", "ncdf4"))
```

### Opció ràpida: regenerar les taules de Flourish

La taula preparada `cetus_final.csv` és a l'arrel del repositori. El segon script la busca a `rawdata/cetus_final.csv`. Per executar-lo sense tornar a preparar les dades:

```r
dir.create("rawdata", showWarnings = FALSE)
if (!file.exists("rawdata/cetus_final.csv")) {
  stopifnot(file.copy("cetus_final.csv", "rawdata/cetus_final.csv"))
}
source("analisi_grafics_cetus.R")
```

### Preparació completa: partir de les dades originals

- Extreu `event.txt`, `occurrence.txt` i `extendedmeasurementorfact.txt` del ZIP de CETUS a `rawdata/dwca-cetus_cetaceans-v1/`. Els dos fitxers XML del repositori són metadades i no substitueixen aquestes tres taules.
- Conserva `rawdata/noaa_psl_2d74_d418_a6fb_37cf_1945_1529.nc` amb el nom que ja té i afegeix `rawdata/noaa_snpp_chla_monthly_20c3_696f_cff0_U1794947857625.nc` amb el subconjunt de clorofil·la-a original.
- Executa els scripts en aquest ordre:

```r
source("preparacio_dades_cetus.R") # Genera rawdata/cetus_final.csv
source("analisi_grafics_cetus.R")  # Genera els CSV de flourish/
```

## De les taules a la història

`analisi_grafics_cetus.R` genera sis fitxers a `flourish/`: `mapa.csv`, `temperatura.csv`, `clorofilla.csv`, `onatge.csv`, `vent.csv` i `mesos.csv`. El repositori inclou els sis CSV base. Els scripts generen les dades dels gràfics, però no la configuració de Flourish ni el muntatge a Canva.

Per refer els textos emergents dels gràfics de vent i onatge, afegeix una columna `detall` amb el text de cada grup (per exemple, «60 de 178 posicions amb detecció» a Douglas 1). Assigna `detall` a les dades del text emergent a Flourish i deixa `taxa_deteccio` com a valor de les barres. Els CSV base no inclouen aquesta columna. Si tens una còpia editada a mà, desa-la a part abans de tornar a executar l'script, perquè reescriu els fitxers de sortida.

## Llicències

- **Codi R:** la llicència MIT està prevista per als dos scripts d'R. Fins que no s'afegeixi el fitxer `LICENSE`, el repositori no declara una llicència oberta per al codi.
- **Dades CETUS:** [CC BY-NC 4.0](https://creativecommons.org/licenses/by-nc/4.0/). Cal citar la font, enllaçar la llicència i indicar els canvis si es comparteixen les dades o les taules derivades de CETUS per a ús no comercial. Aquesta llicència no es transforma en MIT. Les dades NOAA es regeixen pels termes dels seus productes, enllaçats més amunt.

## Ús de la IA

Vaig fer servir IA generativa per corregir, millorar i depurar els dos scripts d'R: el primer combina les dades de CETUS amb les de temperatura i clorofil·la-a, i el segon genera els CSV dels gràfics. També li vaig demanar una revisió dels gràfics i de les fonts, i un esborrany d'aquest README.

Jo vaig plantejar la pregunta del projecte, vaig generar i executar els scripts a RStudio i vaig muntar els gràfics a Flourish. I tot el diseny a Canva. 
