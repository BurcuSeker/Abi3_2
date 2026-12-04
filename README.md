# The microglial-expressed late-onset Alzheimer’s disease Abi3 S209F risk variant impairs amyloid plaque compaction and neurovascular function 


*Manuscript-associated analysis code, source data and scientific workflows*

## About the study

This study investigates how the Alzheimer's disease-associated ABI3 risk variant alters microglia–amyloid interactions, plaque morphology, capillary gliovascular integrity and neurovascular function. Using the APPPS1 mouse model, the study integrates quantitative microscopy, in vivo functional imaging and single-nucleus RNA sequencing.

<p align="center">
  <img src="assets/abi3_study_overview.png" alt="Graphical summary of the ABI3 study" width="640">
</p>

*Graphical summary of the study's findings and proposed mechanistic relationships.*

## Explore the analyses

Select an illustration or title to open its dedicated analysis page. The workflow illustrations are schematic.

### Amyloid pathology and microglial interactions

<table>
<tr>
<td width="50%" valign="top">
<a href="Fig03h_i_Plaque_diffusivity/"><img src="Fig03h_i_Plaque_diffusivity/workflow_figures/conceptual_workflow.png" alt="Plaque fluorescence intensity analysis workflow" width="100%"></a>
<h4><a href="Fig03h_i_Plaque_diffusivity/">Figure 3h–i · Plaque diffusivity</a></h4>
Fluorescence intensity profiling of reconstructed Methoxy-X04-positive plaques using median and maximum voxel intensities.
</td>
<td width="50%" valign="top">
<a href="Fig04e_Microglia_plaque_interaction_plaque_volume/"><img src="Fig04e_Microglia_plaque_interaction_plaque_volume/workflow_figures/conceptual_workflow.png" alt="Microglial fluorescence within plaque surfaces" width="100%"></a>
<h4><a href="Fig04e_Microglia_plaque_interaction_plaque_volume/">Figure 4e · Microglia–plaque interactions</a></h4>
Quantification of Iba1 fluorescence within reconstructed amyloid plaque volumes and its association with plaque size.
</td>
</tr>
<tr>
<td valign="top">
<a href="Suppl_Fig6_Plaque_fragmentation/"><img src="Suppl_Fig6_Plaque_fragmentation/workflow_figures/conceptual_workflow.png" alt="Amyloid aggregate volume distribution workflow" width="100%"></a>
<h4><a href="Suppl_Fig6_Plaque_fragmentation/">Supplementary Figure 6 · Plaque fragmentation</a></h4>
Volume-based classification and probability density distributions of reconstructed amyloid objects, including smaller aggregates.
</td>
<td></td>
</tr>
</table>

### Vascular pathology and function

<table>
<tr>
<td valign="top">
<a href="Fig5_c_d_e_arterial_amyloid_beta_analysis/"><img src="Fig5_c_d_e_arterial_amyloid_beta_analysis/workflow_figures/conceptual_workflow.png" alt="Arterial amyloid image analysis" width="100%"></a>
<h4><a href="Fig5_c_d_e_arterial_amyloid_beta_analysis/">Figure 5c–e · Arterial amyloid-β</a></h4>
Fiji/ImageJ-based quantification of vascular markers and amyloid-β within defined arterial regions.
</td>
<td width="50%" valign="top">
<a href="Fig7_e_f_neuronal_activity_analysis/"><img src="Fig7_e_f_neuronal_activity_analysis/workflow_figures/conceptual_workflow.png" alt="Neuronal calcium imaging analysis workflow" width="100%"></a>
<h4><a href="Fig7_e_f_neuronal_activity_analysis/">Figure 7e–f · Neuronal calcium activity</a></h4>
Spontaneous and stimulus-evoked neuronal calcium activity, with visualization of accompanying vascular diameter responses.
</td>
</tr>
<tr>
<td width="50%" valign="top">
<a href="Fig7_k_l_LSCI_analysis/"><img src="Fig7_k_l_LSCI_analysis/workflow_figures/automatic_detection.png" alt="Automated detection of perfusion responses" width="100%"></a>
<h4><a href="Fig7_k_l_LSCI_analysis/">Figure 7k–l · Laser speckle contrast imaging</a></h4>
Cortical perfusion analysis using the previously published investigator-independent MATLAB methodology, including functional hyperemia workflows.
</td>
<td valign="top"><a href="Fig7h_i_vessel_max_dilation_analysis/"><img src="Fig7h_i_vessel_max_dilation_analysis/workflow_figures/conceptual_workflow.svg" alt="Simultaneous neuronal and vascular imaging and vessel dilation analysis" width="100%"></a>
<h4><a href="Fig7h_i_vessel_max_dilation_analysis/">Figure 7h–i · Vessel dilation</a></h4>Quantification of stimulus-associated vascular diameter responses.</td>
</tr>
</table>

### Molecular profiling

**[Single-nucleus RNA sequencing (snRNA-seq)](snRNAseq/)** — Brain cell populations and genotype-associated transcriptional changes.

## Data and code availability

- [Compiled source data](all_data/) — data tables for main and supplementary figures.
- [Open Science Framework (OSF)](https://doi.org/10.17605/OSF.IO/SYZGA) — externally hosted example recordings and imaging data.
- Figure-specific folders above — source measurements, analysis scripts, software requirements and instructions.

Start with the README in the relevant analysis folder. Reproducibility scope, external dependencies and any limitations are documented within each workflow.

## Citation and contact

Please cite the associated ABI3 manuscript when using the study-specific data or code. Methodological references and software attribution are provided in the respective analysis folders. For questions, please contact the manuscript authors.
