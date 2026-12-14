---
title: "MOSAIC: a spatial model of endemic cholera"
author: "John R Giles"
site: bookdown::bookdown_site
documentclass: book
geometry: "margin=1in"
url: https://docs.idmod.org/MOSAIC-docs/
description: |
  Model description and documentation for MOSAIC 2.0.0, the final release of the
  Metapopulation Outbreak Simulation And Interventions for Cholera (MOSAIC), a spatial
  model of endemic cholera in Sub-Saharan Africa.
---

# {-}

<center><img src="./logo/logo.jpg" width="450" style="box-shadow: 3px 3px 3px lightgray; border: 0.1px solid gray;"></center>

\

<center><span style="color:#808080; font-size:13px;">*Final edition: MOSAIC 2.0.0, December 2026.*</span></center>

## Welcome {-}

Welcome to the documentation of the **Metapopulation Outbreak Simulation And Interventions for Cholera (MOSAIC)**. MOSAIC simulates the transmission dynamics of cholera in Sub-Saharan Africa (SSA) and provides tools to understand the impact of interventions, such as vaccination, and of environmental drivers such as climate. Its transmission engine was first built on the Light-agent Spatial Model for ERadication ([LASER](https://github.com/InstituteforDiseaseModeling/laser)) platform, in the [laser-cholera](https://github.com/InstituteforDiseaseModeling/laser-cholera) package, and runs as an R port of that engine inside the [MOSAIC R package](https://github.com/InstituteforDiseaseModeling/MOSAIC-pkg).

This is the final edition of the site. It describes MOSAIC 2.0.0, released in December 2026, the last release of the model: cholera is no longer an actively developed MOSAIC disease system. The chapters describe the model, its data (surveillance to November 2026) and its calibration as they stand at that release. The [Model versions](#model-versions) chapter records the release history, the evidence behind the main design choices and the known limitations of the final model, and the [Code](#code) chapter gives the tagged release to install.

## Contact {-}

MOSAIC was developed by a team of researchers at the Institute for Disease Modeling (IDM) dedicated to developing modeling methods and software tools that help decision-makers understand and respond to infectious disease outbreaks. This website was maintained by John Giles ([`@gilesjohnr`](https://github.com/gilesjohnr)). For questions, contact John Giles (john.giles@gatesfoundation.org), Jillian Gauld (jillian.gauld@gatesfoundation.org), and/or Rajiv Sodhi (rajiv.sodhi@gatesfoundation.org). The MOSAIC R package benefited from contributions by Christopher Lorton, Tony Ting, Dejan Lukacevic, and Meikang Wu.

## Funding {-}

This work was developed at the Institute for Disease Modeling in support of funded research grants made by the Gates Foundation.

<center>
<img src="./logo/idmod-logo-1.jpg" width="300" style="margin: 20px 20px;">
<img src="./logo/Logotype_dark.png" width="300" style="margin: 20px 20px;">
</center>

<center><span style="color:#808080; font-size:13px;">
&copy; 2024&ndash;2026, Gates Foundation. All rights reserved. [Privacy and Cookies Notice](https://www.gatesfoundation.org/Privacy-and-Cookies-Notice) | [Terms of Use](https://www.gatesfoundation.org/Terms-of-Use)
</span></center>
