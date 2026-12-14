# Rationale {#rationale}

## Background

The seventh cholera pandemic reached Africa in 1970, and genomic evidence shows that a single expanded lineage of *Vibrio cholerae* O1 has been introduced to the continent at least 11 times since then, most recently from Asia ([Weill et al. 2017](https://doi.org/10.1126/science.aad5901)). Cholera has since become endemic in many countries in Sub-Saharan Africa (SSA). Outbreaks have occurred every year over the past five decades, and a significant surge in transmission has been observed since 2021, consistent with a global increase in cases and deaths during this time. This increase is likely driven by a combination of factors such as climate, disruptions to municipal services due to conflict, population displacement, and shortages of the Oral Cholera Vaccine (OCV). MOSAIC was built as a spatial model of endemic cholera that accounts for these drivers of transmission and gives insight into the most impactful interventions, to support cholera control.

<iframe src="https://ourworldindata.org/grapher/number-reported-cases-of-cholera?tab=map" loading="lazy" style="width: 100%; height: 500px; border: 0px none;" allow="web-share; clipboard-write"></iframe>

## OCV Stockpiles

Containing cholera transmission relies primarily on improvements to Water, Sanitation, and Hygiene (WASH) and the use of the OCV. However, implementing WASH improvements takes time, and in conflict-affected areas, poor infrastructure often hinders progress. As a result, OCV remains a critical tool for slowing cholera spread in both outbreak and endemic settings.

The global OCV stockpile has repeatedly fallen short of demand. In October 2022 the International Coordinating Group on Vaccine Provision (ICG) suspended the standard two-dose regimen in outbreak response and moved to single-dose campaigns ([WHO 2022](https://www.who.int/news/item/19-10-2022-shortage-of-cholera-vaccines-leads-to-temporary-suspension-of-two-dose-strategy--as-cases-rise-worldwide)). A key question is therefore how best to allocate a limited supply of OCV, through reactive and preventive campaigns, to reduce transmission and to support the goal of the Global Task Force on Cholera Control (GTFCC) [roadmap](https://www.gtfcc.org/about-gtfcc/roadmap-2030/) of reducing cholera deaths by 90% by 2030. MOSAIC was designed to inform such choices: which countries to prioritize, which dosing schedules to use and how much OCV is needed.

## Climate and Environmental Drivers

Environmental factors play a crucial role in cholera outbreaks, with extreme weather events creating local conditions that foster *V. cholerae* transmission. MOSAIC represents these conditions through an environmental suitability index, estimated by a deep-learning model from local climate, the El Niño Southern Oscillation and flood records (see [Modeling environmental suitability](#modeling-environmental-suitability)). Climate model projections and ENSO forecasts extend the index several months beyond the data, so that the model can forecast where conditions favour transmission. MOSAIC does not include scenarios of long-term climate change.

## Data and Modeling

A significant challenge in controlling cholera transmission in SSA is the lack of comprehensive data sets and dynamic models designed to support ongoing policy-making. The persistent endemic nature of cholera in SSA presents a complex quantitative challenge, requiring sophisticated models to produce meaningful inferences. Models that incorporate the necessary natural history and disease dynamics, and operate at adequate spatial and temporal scales, are crucial for providing timely and actionable information to address ongoing and future cholera outbreaks.

Our goal with the MOSAIC framework was to create a landscape-scale transmission model for cholera in SSA. Its default configuration covers 40 countries, and the model accepts any set of named locations, including subnational units. It draws on an array of historical and recent data sources that include incidence and mortality reports, patterns of human movement, WASH, OCV campaigns, and climate variables (see [Data](#data)).

The questions MOSAIC was built to address are when and where to administer a limited supply of OCV, and how environmental conditions such as severe weather shape outbreaks. The final model is calibrated to national surveillance data, and its forecasts are assessed by rolling-origin cross-validation (see [Model forecasting](#model-forecasting)).
