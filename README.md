# SMEFT Gridpack Tools

ZH → ll + bb SMEFT reweight gridpack generation & analysis tools.

## Repository Structure

```
SMEFT_gridpack_tools/
├── gridpack_generation.sh              # Generate gridpacks from cards
├── runcmsgrid_LO.sh                    # Run LO gridpack locally
├── runcmsgrid_NLO.sh                   # Run NLO gridpack locally
├── submit_gridpack_generation.sh       # Submit gridpack generation jobs !!!! I not use these way like submit_gridpack_*.sh Please use the way in Draw_new_20260706_for_reweight to genlhe event and see https://github.com/Yang-Hz-debug/HTcondor_for-SMEFT-gridpick to gen gridpick
├── submit_gridpack_generation_local.sh # Submit gridpack generation locally
├── submit_condor_gridpack_generation.sh # Submit gridpack generation via Condor
│
├── cards/                              # MadGraph cards for gridpack generation
│   ├── changecard.py                   # Script to batch modify card settings
│   ├── ZH_Hto2B_Zto2L_SMEFTsim_topU3l_SM/      # SM cards (reference)
│   ├── ZH_Hto2B_Zto2L_SMEFTsim_topU3l_HB0p18/  # HB=0.18 cards (example)
│   ├── ZH_Hto2B_Zto2L_SMEFTsim_topU3l_HW0p4/   # HW=0.4 cards (example)
│   └── ZH_ZToLL_1j_SMEFTsim_topU3l_SM/         # Z→ll + 1j SM cards
│
├── Condor_HTout/                       # Condor job monitoring tools
│   └── not_run_OK_chacklog.sh          # Check condor job success/failure
│
└── Draw_new_20260706_for_reweight/     # Analysis & plotting scripts
    ├── add_cd_to_path_in_ZH_Hto2B_Zto2L_SMEFTsim_topU3l_xxx_runcmsgrid.sh
    │       # Fix: add `cd` to absolute path in gridpack's runcmsgrid.sh
    ├── run_all.sh                      # Main driver: extract → generate → convert → plot
    ├── submit_condor_jobs.sh           # Batch submit HTcondor jobs for event generation
    ├── check_samples.sh                # Check LHE/ROOT status & auto-convert LHE→ROOT
    ├── extract_cross_section.sh        # Extract cross-sections from log files
    ├── draw_hb_hw_test.py              # Final plotting + ratio output
    ├── lhetoroot_test.py               # LHE → ROOT conversion script
    ├── Do_draw_hb_hw_test.sh           # Wrapper to run drawing for HB and HW
    ├── Do_lhetoroot_test.sh            # Wrapper to run LHE→ROOT conversion
    ├── test_local.sh                   # Local test script
    ├── python_config.txt               # Auto-generated Python config by extract_cross_section.sh
    ├── all_cross_sections.txt          # Cross-section summary
    └── Old_result_good/                # Reference good results
```

## Script Descriptions

### 1. `Draw_new_20260706_for_reweight/` — Analysis Workflow

#### `add_cd_to_path_in_ZH_Hto2B_Zto2L_SMEFTsim_topU3l_xxx_runcmsgrid.sh`
Fixes gridpack's `runcmsgrid.sh` by prepending `cd /absolute/path` after `#!/bin/bash`. This ensures the script runs from its own directory when submitted from a different working directory, making it compatible with the automation system.

#### `run_all.sh`
Main driver script with 4 steps:
1. **Extract**: Copy & extract tarballs from the tarball source directory
2. **Generate** (commented out): Run gridpack to produce LHE events
3. **Convert** (commented out): LHE → ROOT conversion
4. **Draw** (commented out): Plot distributions + output ratio files

#### `submit_condor_jobs.sh`
Batch creates and submits HTcondor jobs for event generation. Key features:
- Uses `module load lxbatch/eossubmit` for EOS directory submission
- Creates `submit.jds` files for Condor
- Checks existing LHE/ROOT files before submitting
- Automatically skips samples with sufficient events
- **Note**: For AFS submission, use `module unload lxbatch/eossubmit`

#### `check_samples.sh`
Checks status of all samples (LHE & ROOT files). For samples with sufficient LHE events but missing/incomplete ROOT files, it automatically runs LHE→ROOT conversion and deletes the LHE file afterward to save disk space.

#### `extract_cross_section.sh`
Batch extracts cross-sections from `gridpack_generation.log` files in sample directories. Generates:
- `all_cross_sections.txt` — text summary
- `all_cross_sections.csv` — CSV format
- `python_config.txt` — Python configuration code ready to be copied into `draw_hb_hw_test.py`

#### `draw_hb_hw_test.py`
Main plotting script. Reads existing `ZH_analysis.root` files, fills histograms, scales them by cross-section & luminosity, and produces:
- Distribution plots (angle_zh, h_pt, h_eta, theta_h_inZRest, z_mass, h_mass) as PNG
- Ratio files: `ratio_hpt_HB_norm.txt`, `ratio_hpt_HB_nonorm.txt`, `ratio_hpt_HW_norm.txt`, `ratio_hpt_HW_nonorm.txt`

**To configure**: Copy the `sampleNames`, `sampleLabels`, `crossSections`, and `colors` arrays from `python_config.txt` into `draw_hb_hw_test.py`.

**HB/HW both plotting**: The HW plotting section is currently commented out in `draw_hb_hw_test.py`. To enable both HB and HW simultaneously, uncomment the HW block.

#### `lhetoroot_test.py`
Converts `cmsgrid_final.lhe` → `ZH_analysis.root`. Reads LHE events, extracts Z and H boson 4-momenta, calculates derived variables (pt, eta, mass, angle_zh, etc.).

### 2. `cards/` — MadGraph Configuration Cards

Each sample has a dedicated directory containing 5 card files:
- `*_proc_card.dat` — Process definition
- `*_run_card.dat` — Run parameters (energy, cuts, etc.)
- `*_customizecards.dat` — Custom parameter settings
- `*_extramodels.dat` — External model files
- `*_reweight_card.dat` — Reweighting configuration

Use `changecard.py` to batch modify settings across all cards.

### 3. `Condor_HTout/` — Condor Monitoring

#### `not_run_OK_chacklog.sh`
Checks `*.err` files for "Directory not empty" errors to identify failed Condor jobs. Generates:
- Clean parameter lists for re-submission
- `rm_commands.txt` with commands to delete failed job directories
- Summary of successful/failed runs

## Workflow

### Step 1: Generate gridpacks
```bash
#./gridpack_generation.sh <card_name>  I not use this way

see https://github.com/Yang-Hz-debug/HTcondor_for-SMEFT-gridpick is how i make gridpick, and i suggest you could try to run this in local first.
```

### Step 2: Submit event generation
```bash
cd Draw_new_20260706_for_reweight

#first:
./run_all.sh                   # To extract gridpicks


module load lxbatch/eossubmit   # For EOS submission
./submit_condor_jobs.sh         # Submit HTcondor jobs
```

### Step 3: Check results & convert
```bash
./check_samples.sh              # Check status & auto-convert LHE→ROOT
```

### Step 4: Extract cross-sections & plot
```bash
./extract_cross_section.sh      # Extract XS from logs
# Copy python_config.txt sections into draw_hb_hw_test.py
# For HB-only:  python3 draw_hb_hw_test.py HB
# For HW-only:  python3 draw_hb_hw_test.py HW
# For both:     uncomment HW block in draw_hb_hw_test.py, then run both
```

## Notes

- **EOS submission**: Use `module load lxbatch/eossubmit` before `condor_submit`
- **AFS submission**: Use `module unload lxbatch/eossubmit`
- LHE files are large (several GB each); the workflow auto-deletes them after ROOT conversion
- The `run_all.sh` script has Step 1 (extraction) active; Steps 2-4 are commented out for safety — uncomment when ready
