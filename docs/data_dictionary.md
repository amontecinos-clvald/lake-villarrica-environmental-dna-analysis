# Synthetic data dictionary

The demonstration is synthetic. The processed table contains the following 25 fields. Environmental predictors used in modeling are standardized; consult `data/synthetic/scaling_parameters.csv` for transformations and `synthetic_raw.csv` for original simulated values. Units in names refer to the underlying measurements, not standardized scores.

| Field | Description |
|---|---|
| Id_sample | Sample identifier |
| Week | Sampling week, categorical |
| Dia | Sampling date |
| NH4_mgL | Ammonium concentration (mg/L before scaling) |
| Ntotal_mgL | Total nitrogen (mg/L before scaling) |
| Ptotal_mgL | Total phosphorus (mg/L before scaling) |
| Sitio | Synthetic sampling site |
| Comu | Municipality label |
| pH | Water pH before scaling |
| ORP (mV) | Oxidation-reduction potential |
| O2_mgL | Dissolved oxygen (mg/L before scaling) |
| Cond_uScm | Conductivity (µS/cm) |
| CondAbs_uScm | Absolute conductivity (µS/cm) |
| TDS (ppm) | Total dissolved solids |
| Turb_FNU | Turbidity (FNU) |
| Temp_agua | Water temperature (°C before scaling) |
| Presion_PSI | Pressure (psi) |
| Cond. Climática | Weather category |
| Filtro | Filter category, nominal pore size |
| DNA_ngul | Total extracted DNA concentration (ng/µL) |
| log_DNA | Log-transformed DNA concentration |
| Bact16S | Binary bacterial 16S PCR detection |
| Dolicho_PCR | Binary Dolichospermum PCR detection |
| Microcystis_PCR | Binary Microcystis PCR detection |
| Dia_num | Numeric sampling date, standardized |

Binary detection: 1 = detected, 0 = not detected. Non-detection does not establish absence. No real sampling coordinates or empirical observations are supplied.
