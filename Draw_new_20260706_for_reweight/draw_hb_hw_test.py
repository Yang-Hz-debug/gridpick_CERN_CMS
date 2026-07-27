
#!/usr/bin/env python3
#===============================================================================
# Python equivalent of draw_hb_hw_250k.C
# Modified for testing: uses existing ZH_analysis.root files
# (no event limit needed here - just reads existing root files)
#===============================================================================

import sys
import math
import ROOT
from array import array

def draw_hb_hw_test(wcType="HB"):
    # Set style
    ROOT.gStyle.SetOptStat(0)
    ROOT.gStyle.SetPadTickY(1)
    ROOT.gStyle.SetPadTickX(1)
    
    luminosity = 26671.7  # pb^-1 (2022postEE)
    nMaxSamples = 100
    
    # ============================================================
    # Define samples: select HB or HW
    # ============================================================
    prefix = "ZH_Hto2B_Zto2L_SMEFTsim_topU3l"
    
    nSamples = 0
    sampleNames = []
    sampleLabels = []
    crossSections = []
    colors = []
    
    # if wcType == "HB":
    #     nSamples = 5
    #     sampleNames = [prefix + "_HB0p9", prefix + "_HB0p45", prefix + "_HB0p18", prefix + "_HB1p35", prefix + "_SM"]
    #     sampleLabels = ["SMEFT c_{HB} = 0.9", "SMEFT c_{HB} = 0.45", "SMEFT c_{HB} = 0.18", "SMEFT c_{HB} = 1.35", "SM prediction"]
    #     crossSections = [0.08099259, 0.07784847, 0.07583739, 0.08560407, 0.07458968]
    #     colors = [ROOT.kRed+1, ROOT.kGreen+2, ROOT.kBlue+2, ROOT.kMagenta+2, ROOT.kBlack]
    # elif wcType == "HW":
    #     nSamples = 3
    #     sampleNames = [prefix + "_HW0p4", prefix + "_HW0p16", prefix + "_SM"]
    #     sampleLabels = ["SMEFT c_{HW} = 0.4", "SMEFT c_{HW} = 0.16", "SM prediction"]
    #     crossSections = [0.09886869, 0.08344996, 0.07458968]
    #     colors = [ROOT.kRed+1, ROOT.kGreen+2, ROOT.kBlack]
    if wcType == "HB":
        nSamples = 36#  34 # 37
        sampleNames = [
         #  prefix + "_HB0p01",
           prefix + "_HB0p0848",
           prefix + "_HB0p1595",
            prefix + "_HB0p18",
            prefix + "_HB0p2343",
            prefix + "_HB0p309",
            prefix + "_HB0p3838",
            prefix + "_HB0p45",
            prefix + "_HB0p4585",
            prefix + "_HB0p5333",
            prefix + "_HB0p608",
            prefix + "_HB0p6828",
            prefix + "_HB0p7575",
            prefix + "_HB0p8323",
            prefix + "_HB0p9",
            prefix + "_HB0p907",
            prefix + "_HB0p9818",
            prefix + "_HB1p0565",
            prefix + "_HB1p1313",
            prefix + "_HB1p206",
            prefix + "_HB1p2808",
            prefix + "_HB1p35",
            prefix + "_HB1p3555",
            prefix + "_HB1p4303",
            prefix + "_HB1p505",
            prefix + "_HB1p5798",
            prefix + "_HB1p6545",
            prefix + "_HB1p7293",
            prefix + "_HB1p804",
            prefix + "_HB1p8787",
            prefix + "_HB1p9535",
            prefix + "_HB2p0282",
            prefix + "_HB2p103",
            prefix + "_HB2p1778",
            prefix + "_HB2p2525",
            prefix + "_HB2p3273",
            prefix + "_SM"
        ]
        sampleLabels = [
          # "SMEFT c_{HB} = 0.01",
           "SMEFT c_{HB} = 0.0848",
           "SMEFT c_{HB} = 0.1595",
            "SMEFT c_{HB} = 0.18",
            "SMEFT c_{HB} = 0.2343",
            "SMEFT c_{HB} = 0.309",
            "SMEFT c_{HB} = 0.3838",
            "SMEFT c_{HB} = 0.45",
            "SMEFT c_{HB} = 0.4585",
            "SMEFT c_{HB} = 0.5333",
            "SMEFT c_{HB} = 0.608",
            "SMEFT c_{HB} = 0.6828",
            "SMEFT c_{HB} = 0.7575",
            "SMEFT c_{HB} = 0.8323",
            "SMEFT c_{HB} = 0.9",
            "SMEFT c_{HB} = 0.907",
            "SMEFT c_{HB} = 0.9818",
            "SMEFT c_{HB} = 1.0565",
            "SMEFT c_{HB} = 1.1313",
            "SMEFT c_{HB} = 1.206",
            "SMEFT c_{HB} = 1.2808",
            "SMEFT c_{HB} = 1.35",
            "SMEFT c_{HB} = 1.3555",
            "SMEFT c_{HB} = 1.4303",
            "SMEFT c_{HB} = 1.505",
            "SMEFT c_{HB} = 1.5798",
            "SMEFT c_{HB} = 1.6545",
            "SMEFT c_{HB} = 1.7293",
            "SMEFT c_{HB} = 1.804",
            "SMEFT c_{HB} = 1.8787",
            "SMEFT c_{HB} = 1.9535",
            "SMEFT c_{HB} = 2.0282",
            "SMEFT c_{HB} = 2.103",
            "SMEFT c_{HB} = 2.1778",
            "SMEFT c_{HB} = 2.2525",
            "SMEFT c_{HB} = 2.3273",
            "SM prediction"
        ] #  0.07468413, ROOT.kRed+1,
        crossSections = [0.07514109, 0.07572382,  0.07583739, 0.07621249, 0.07680034, 0.07735536, 0.07784847, 0.07790954, 0.07759304, 0.0785533, 0.07953754, 0.07994801, 0.0804667, 0.08099259, 0.08106417, 0.08167061, 0.08246233, 0.08321235, 0.08396723, 0.08481657, 0.08560407, 0.08565087, 0.08660493, 0.08746606, 0.0884531, 0.0890701, 0.09001941, 0.09133729, 0.0922969, 0.09332425, 0.09420186, 0.09520113, 0.09618936, 0.09781787, 0.09921425, 0.07458968]
        colors = [   ROOT.kGreen+2, ROOT.kBlue+2, ROOT.kMagenta+2, ROOT.kCyan+2, ROOT.kOrange+2, ROOT.kTeal+2, ROOT.kViolet+2, ROOT.kPink+2, ROOT.kYellow+2, ROOT.kRed+1, ROOT.kGreen+2, ROOT.kBlue+2, ROOT.kMagenta+2, ROOT.kCyan+2, ROOT.kOrange+2, ROOT.kTeal+2, ROOT.kViolet+2, ROOT.kPink+2, ROOT.kYellow+2, ROOT.kRed+1, ROOT.kGreen+2, ROOT.kBlue+2, ROOT.kMagenta+2, ROOT.kCyan+2, ROOT.kOrange+2, ROOT.kTeal+2, ROOT.kViolet+2, ROOT.kPink+2, ROOT.kYellow+2, ROOT.kRed+1, ROOT.kGreen+2, ROOT.kBlue+2, ROOT.kMagenta+2, ROOT.kCyan+2, ROOT.kOrange+2, ROOT.kBlack]

    elif wcType == "HW":
        nSamples = 35
        sampleNames = [
            prefix + "_HW0p005",
            prefix + "_HW0p0424",
            prefix + "_HW0p0798",
            prefix + "_HW0p1171",
            prefix + "_HW0p1545",
            prefix + "_HW0p16",
            prefix + "_HW0p1919",
            prefix + "_HW0p2293",
            prefix + "_HW0p2666",
            prefix + "_HW0p304",
            prefix + "_HW0p3414",
            prefix + "_HW0p3788",
            prefix + "_HW0p4",
            prefix + "_HW0p4161",
            prefix + "_HW0p4535",
            prefix + "_HW0p4909",
            prefix + "_HW0p5282",
            prefix + "_HW0p5656",
            prefix + "_HW0p603",
            prefix + "_HW0p6404",
            prefix + "_HW0p6778",
            prefix + "_HW0p7151",
            prefix + "_HW0p7525",
            prefix + "_HW0p7899",
            prefix + "_HW0p8273",
            prefix + "_HW0p8646",
            prefix + "_HW0p902",
            prefix + "_HW0p9394",
            prefix + "_HW0p9768",
            prefix + "_HW1p0141",
            prefix + "_HW1p0515",
            prefix + "_HW1p0889",
            prefix + "_HW1p1262",
            prefix + "_HW1p1636",
            prefix + "_SM"
        ]
        sampleLabels = [
            "SMEFT c_{HW} = 0.005",
            "SMEFT c_{HW} = 0.0424",
            "SMEFT c_{HW} = 0.0798",
            "SMEFT c_{HW} = 0.1171",
            "SMEFT c_{HW} = 0.1545",
            "SMEFT c_{HW} = 0.16",
            "SMEFT c_{HW} = 0.1919",
            "SMEFT c_{HW} = 0.2293",
            "SMEFT c_{HW} = 0.2666",
            "SMEFT c_{HW} = 0.304",
            "SMEFT c_{HW} = 0.3414",
            "SMEFT c_{HW} = 0.3788",
            "SMEFT c_{HW} = 0.4",
            "SMEFT c_{HW} = 0.4161",
            "SMEFT c_{HW} = 0.4535",
            "SMEFT c_{HW} = 0.4909",
            "SMEFT c_{HW} = 0.5282",
            "SMEFT c_{HW} = 0.5656",
            "SMEFT c_{HW} = 0.603",
            "SMEFT c_{HW} = 0.6404",
            "SMEFT c_{HW} = 0.6778",
            "SMEFT c_{HW} = 0.7151",
            "SMEFT c_{HW} = 0.7525",
            "SMEFT c_{HW} = 0.7899",
            "SMEFT c_{HW} = 0.8273",
            "SMEFT c_{HW} = 0.8646",
            "SMEFT c_{HW} = 0.902",
            "SMEFT c_{HW} = 0.9394",
            "SMEFT c_{HW} = 0.9768",
            "SMEFT c_{HW} = 1.0141",
            "SMEFT c_{HW} = 1.0515",
            "SMEFT c_{HW} = 1.0889",
            "SMEFT c_{HW} = 1.1262",
            "SMEFT c_{HW} = 1.1636",
            "SM prediction"
        ]
        crossSections = [0.07479149, 0.07702279, 0.0787815, 0.08077412, 0.08304346, 0.08344996, 0.08529226, 0.08770142, 0.09024687, 0.09250697, 0.09495896, 0.09753686, 0.09886869, 0.1002445, 0.1033784, 0.1057639, 0.1084731, 0.111084, 0.1131475, 0.1169405, 0.1204714, 0.1241154, 0.1271066, 0.1300819, 0.1333301, 0.1365703, 0.1397029, 0.1431421, 0.1465036, 0.1496989, 0.1522677, 0.1559475, 0.1594147, 0.1637633, 0.07458968]
        colors = [ROOT.kRed+1, ROOT.kGreen+2, ROOT.kBlue+2, ROOT.kMagenta+2, ROOT.kCyan+2, ROOT.kOrange+2, ROOT.kTeal+2, ROOT.kViolet+2, ROOT.kPink+2, ROOT.kYellow+2, ROOT.kRed+1, ROOT.kGreen+2, ROOT.kBlue+2, ROOT.kMagenta+2, ROOT.kCyan+2, ROOT.kOrange+2, ROOT.kTeal+2, ROOT.kViolet+2, ROOT.kPink+2, ROOT.kYellow+2, ROOT.kRed+1, ROOT.kGreen+2, ROOT.kBlue+2, ROOT.kMagenta+2, ROOT.kCyan+2, ROOT.kOrange+2, ROOT.kTeal+2, ROOT.kViolet+2, ROOT.kPink+2, ROOT.kYellow+2, ROOT.kRed+1, ROOT.kGreen+2, ROOT.kBlue+2, ROOT.kMagenta+2, ROOT.kBlack]

    else:
        print("Error: wcType must be HB or HW")
        return
    
    # ============================================================
    # Histogram settings
    # ============================================================
    nVars = 6
    varNames = ["angle_zh", "h_pt", "h_eta", "theta_h_inZRest", "z_mass", "h_mass"]
    varTitles = [
        "#theta_{ZH} distribution", 
        "Higgs p_{T} distribution", 
        "Higgs #eta distribution",
        "#theta_{H} in Z rest frame",
        "Z mass distribution",
        "Higgs mass distribution"
    ]
    varXaxis = [
        "#theta_{ZH} [rad]", 
        "p_{T}^{H} [GeV]", 
        "#eta^{H}",
        "#theta_{H} [rad]",
        "M_{Z} [GeV]",
        "M_{H} [GeV]"
    ]
    
    # Binning
    nBins = [20, 5, 20, 20, 40, 40]
    xMin = [0, 0, -5, 0, 70, 100]
    xMax = [math.pi, 500, 5, math.pi, 110, 160]
    
    # Custom bin edges for h_pt (5 bins)
    # Custom bin edges for h_pt (6 bins)
    h_pt_bins = array('d', [0, 60, 120, 200, 300, 450, 900])    
    nPlotPtBins = 6  # number of custom h_pt bins
    # Fine binning for h_pt ratio output: every 10 GeV, last bin >=490
    nFinePtBins =6
    h_pt_fine_bins = array('d', [
        0, 
        60, 
        120,
        200, 
        300, 
        450,
        9999999
    ])

    
    # Arrays to store actual number of events
    nEventsActual = [0] * nMaxSamples
    
    # ============================================================
    # Create histograms
    # ============================================================
    # Use 2D indices: [iVar * nMaxSamples + iSample]
    hists_nonorm = [None] * (nVars * nMaxSamples)
    hists_norm = [None] * (nVars * nMaxSamples)
    
    # Fine pT histograms
    h_pt_fine_norm = [None] * nMaxSamples
    h_pt_fine_nonorm = [None] * nMaxSamples
    
    # Raw event counts per bin
    h_pt_raw = [None] * nMaxSamples
    h_pt_fine_raw = [None] * nMaxSamples
    
    def hist_norm(iVar, iSample):
        return hists_norm[iVar * nMaxSamples + iSample]
    
    def hist_nonorm(iVar, iSample):
        return hists_nonorm[iVar * nMaxSamples + iSample]
    
    def set_hist_norm(iVar, iSample, h):
        hists_norm[iVar * nMaxSamples + iSample] = h
    
    def set_hist_nonorm(iVar, iSample, h):
        hists_nonorm[iVar * nMaxSamples + iSample] = h
    
    for iVar in range(nVars):
        for iSample in range(nSamples):
            # Normalized
            h_norm_name = "{}_{}_norm".format(varNames[iVar], sampleNames[iSample])
            if varNames[iVar] == "h_pt":
                h_norm = ROOT.TH1D(h_norm_name, "", nPlotPtBins, h_pt_bins)
            else:
                h_norm = ROOT.TH1D(h_norm_name, "", nBins[iVar], xMin[iVar], xMax[iVar])
            h_norm.Sumw2()
            set_hist_norm(iVar, iSample, h_norm)
            
            # Non-normalized
            h_nonorm_name = "{}_{}_nonorm".format(varNames[iVar], sampleNames[iSample])
            if varNames[iVar] == "h_pt":
                h_nonorm = ROOT.TH1D(h_nonorm_name, "", nPlotPtBins, h_pt_bins)
            else:
                h_nonorm = ROOT.TH1D(h_nonorm_name, "", nBins[iVar], xMin[iVar], xMax[iVar])
            h_nonorm.Sumw2()
            set_hist_nonorm(iVar, iSample, h_nonorm)
    
    # Fine pT histograms (variable bin edges) and raw count histograms
    for iSample in range(nSamples):
        h_fine_norm_name = "h_pt_fine_{}_norm".format(sampleNames[iSample])
        h_pt_fine_norm[iSample] = ROOT.TH1D(h_fine_norm_name, "", nFinePtBins, h_pt_fine_bins)
        h_pt_fine_norm[iSample].Sumw2()
        
        h_fine_nonorm_name = "h_pt_fine_{}_nonorm".format(sampleNames[iSample])
        h_pt_fine_nonorm[iSample] = ROOT.TH1D(h_fine_nonorm_name, "", nFinePtBins, h_pt_fine_bins)
        h_pt_fine_nonorm[iSample].Sumw2()
        
        # Raw event counts
        h_raw_name = "h_pt_raw_{}".format(sampleNames[iSample])
        h_pt_raw[iSample] = ROOT.TH1D(h_raw_name, "", nPlotPtBins, h_pt_bins)
        
        h_fine_raw_name = "h_pt_fine_raw_{}".format(sampleNames[iSample])
        h_pt_fine_raw[iSample] = ROOT.TH1D(h_fine_raw_name, "", nFinePtBins, h_pt_fine_bins)
    
    # ============================================================
    # Fill histograms
    # ============================================================
    for iSample in range(nSamples):
        fileName = "{}/ZH_analysis.root".format(sampleNames[iSample])
        root_file = ROOT.TFile.Open(fileName)
        if not root_file or root_file.IsZombie():
            print("Error: Could not open file {}".format(fileName))
            continue
        
        tree = root_file.Get("events")
        if not tree:
            print("Error: Could not find tree in file {}".format(fileName))
            root_file.Close()
            continue
        
        nEventsActual[iSample] = tree.GetEntries()
        print("Sample {} has {} events".format(sampleNames[iSample], nEventsActual[iSample]))
        
        for iEntry in range(nEventsActual[iSample]):
            tree.GetEntry(iEntry)
            
            Z_vec = ROOT.TLorentzVector()
            Z_vec.SetPxPyPzE(tree.z_px, tree.z_py, tree.z_pz, tree.z_e)
            H_vec = ROOT.TLorentzVector()
            H_vec.SetPxPyPzE(tree.h_px, tree.h_py, tree.h_pz, tree.h_e)
            
            theta_h_inZRest = 0.0
            if Z_vec.P() > 1e-6:
                boost_vector = Z_vec.BoostVector()
                H_vec_boosted = ROOT.TLorentzVector(H_vec)
                H_vec_boosted.Boost(-boost_vector)
                theta_h_inZRest = H_vec_boosted.Theta()
            
            hist_norm(0, iSample).Fill(tree.angle_zh)
            hist_norm(1, iSample).Fill(tree.h_pt)
            hist_norm(2, iSample).Fill(tree.h_eta)
            hist_norm(3, iSample).Fill(theta_h_inZRest)
            hist_norm(4, iSample).Fill(tree.z_mass)
            hist_norm(5, iSample).Fill(tree.h_mass)
            
            hist_nonorm(0, iSample).Fill(tree.angle_zh)
            hist_nonorm(1, iSample).Fill(tree.h_pt)
            hist_nonorm(2, iSample).Fill(tree.h_eta)
            hist_nonorm(3, iSample).Fill(theta_h_inZRest)
            hist_nonorm(4, iSample).Fill(tree.z_mass)
            hist_nonorm(5, iSample).Fill(tree.h_mass)
            
            h_pt_fine_norm[iSample].Fill(tree.h_pt)
            h_pt_fine_nonorm[iSample].Fill(tree.h_pt)
            
            # Raw counts
            h_pt_raw[iSample].Fill(tree.h_pt)
            h_pt_fine_raw[iSample].Fill(tree.h_pt)
        
        root_file.Close()
    
    # Find minimum number of events
    min_events = min(nEventsActual[:nSamples])
    print("Minimum number of events for non-norm scaling: {}".format(min_events))
    
    # ============================================================
    # Scale histograms
    # ============================================================
    for iVar in range(nVars):
        for iSample in range(nSamples):
            if nEventsActual[iSample] > 0:
                scale_norm = crossSections[iSample] * luminosity / nEventsActual[iSample]
                hist_norm(iVar, iSample).Scale(scale_norm)
                
                if min_events > 0:
                    scale_nonorm = float(min_events) / nEventsActual[iSample]
                    hist_nonorm(iVar, iSample).Scale(scale_nonorm)
    
    for iSample in range(nSamples):
        if nEventsActual[iSample] > 0:
            scale_norm = crossSections[iSample] * luminosity / nEventsActual[iSample]
            h_pt_fine_norm[iSample].Scale(scale_norm)
            
            if min_events > 0:
                scale_nonorm = float(min_events) / nEventsActual[iSample]
                h_pt_fine_nonorm[iSample].Scale(scale_nonorm)
    
    # ============================================================
    # Output ratio values + event counts per pT bin
    # ============================================================
    smIndex = nSamples - 1
    
    def writeRatioOutput(suffix, hists_pt, hists_pt_fine, hists_pt_raw_local, hists_pt_fine_raw_local):
        ratioFileName = "ratio_hpt_{}_{}.txt".format(wcType, suffix)
        with open(ratioFileName, 'w') as ratioFile:
            ratioFile.write("# Higgs pT bin ratio (SMEFT / SM) for {} - {}\n".format(wcType, suffix))
            ratioFile.write("# --------------------------------------------------\n")
            
            # --- Plotting pT bins ---
            ratioFile.write("\n#=== Per plotting pT bins ===\n")
            ratioFile.write("# bin_low  bin_high")
            for iSample in range(nSamples):
                ratioFile.write("  nevt_{}".format(sampleNames[iSample]))
            ratioFile.write("  ||")
            for iSample in range(nSamples - 1):
                ratioFile.write("  ratio_{}".format(sampleNames[iSample]))
            ratioFile.write("\n")
            
            for bin in range(1, nPlotPtBins + 1):
                binLow = hists_pt[0].GetXaxis().GetBinLowEdge(bin)
                binUp = hists_pt[0].GetXaxis().GetBinUpEdge(bin)
                ratioFile.write(" {:7.0f}  {:7.0f}".format(binLow, binUp))
                for iSample in range(nSamples):
                    ratioFile.write("  {:8.0f}".format(hists_pt_raw_local[iSample].GetBinContent(bin)))
                ratioFile.write("  ||")
                for iSample in range(nSamples - 1):
                    nom = hists_pt[iSample].GetBinContent(bin)
                    denom = hists_pt[smIndex].GetBinContent(bin)
                    if denom > 0:
                        ratioFile.write("  {:8.5f}".format(nom / denom))
                    else:
                        ratioFile.write("   -----")
                ratioFile.write("\n")
            
            # --- 10 GeV bins ---
            ratioFile.write("\n#=== Per 10 GeV bins (last bin >=490) ===\n")
            ratioFile.write("# bin_low  bin_high")
            for iSample in range(nSamples):
                ratioFile.write("  nevt_{}".format(sampleNames[iSample]))
            ratioFile.write("  ||")
            for iSample in range(nSamples - 1):
                ratioFile.write("  ratio_{}".format(sampleNames[iSample]))
            ratioFile.write("\n")
            
            for bin in range(1, nFinePtBins + 1):
                binLow = hists_pt_fine[0].GetXaxis().GetBinLowEdge(bin)
                binUp = hists_pt_fine[0].GetXaxis().GetBinUpEdge(bin)
                ratioFile.write(" {:7.0f}  {:7.0f}".format(binLow, binUp))
                for iSample in range(nSamples):
                    ratioFile.write("  {:8.0f}".format(hists_pt_fine_raw_local[iSample].GetBinContent(bin)))
                ratioFile.write("  ||")
                for iSample in range(nSamples - 1):
                    nom = hists_pt_fine[iSample].GetBinContent(bin)
                    denom = hists_pt_fine[smIndex].GetBinContent(bin)
                    if denom > 0:
                        ratioFile.write("  {:8.5f}".format(nom / denom))
                    else:
                        ratioFile.write("   -----")
                ratioFile.write("\n")
        
        print("Written ratio file: {}".format(ratioFileName))
    
    # Build pT histogram arrays for the lambda
    plot_hists_pt_norm = [hist_norm(1, i) for i in range(nSamples)]
    plot_hists_pt_nonorm = [hist_nonorm(1, i) for i in range(nSamples)]
    
    writeRatioOutput("norm", plot_hists_pt_norm, h_pt_fine_norm, h_pt_raw, h_pt_fine_raw)
    writeRatioOutput("nonorm", plot_hists_pt_nonorm, h_pt_fine_nonorm, h_pt_raw, h_pt_fine_raw)
    
    # ============================================================
    # Drawing (inline for each norm/nonorm case)
    # ============================================================
    # Draw for normalized
    for iVar in range(nVars):
        # Create ratio histograms
        ratioHists = [None] * nMaxSamples
        for iSample in range(nSamples - 1):
            ratioName = "ratio_{}_{}_norm".format(varNames[iVar], sampleNames[iSample])
            hSM = hist_norm(iVar, nSamples - 1)
            hSMEFT = hist_norm(iVar, iSample)
            ratioHists[iSample] = hSMEFT.Clone(ratioName)
            
            for bin in range(1, hSM.GetNbinsX() + 1):
                if hSM.GetBinContent(bin) == 0:
                    ratioHists[iSample].SetBinContent(bin, 0)
            
            ratioHists[iSample].Divide(hSM)
            ratioHists[iSample].SetLineColor(colors[iSample])
            ratioHists[iSample].SetLineWidth(2)
        
        canvas = ROOT.TCanvas("canvas_{}_norm".format(varNames[iVar]), "", 800, 800)
        
        upperPad = ROOT.TPad("upperPad", "", 0, 0.3, 1, 1)
        upperPad.SetBottomMargin(0.03)
        upperPad.SetLeftMargin(0.15)
        upperPad.SetRightMargin(0.05)
        upperPad.Draw()
        upperPad.cd()
        
        max_val = 0
        for iSample in range(nSamples):
            currentMax = hist_norm(iVar, iSample).GetMaximum()
            if currentMax > max_val:
                max_val = currentMax
        
        for iSample in range(nSamples):
            h = hist_norm(iVar, iSample)
            h.SetLineColor(colors[iSample])
            h.SetLineWidth(2)
            h.GetYaxis().SetTitle("Events")
            h.GetYaxis().SetTitleSize(0.05)
            h.GetYaxis().SetTitleOffset(1.1)
            h.GetXaxis().SetTitle("")
            h.GetXaxis().SetLabelSize(0)
            
            if iSample == 0:
                h.SetMaximum(max_val * 1.5)
                h.Draw("HIST")
            else:
                h.Draw("HIST SAME")
        
        legend = ROOT.TLegend(0.60, 0.65, 0.83, 0.85)
        legend.SetBorderSize(0)
        legend.SetFillStyle(0)
        legend.SetTextSize(0.04)
        for iSample in range(nSamples):
            legend.AddEntry(hist_norm(iVar, iSample), sampleLabels[iSample], "l")
        legend.Draw()
        
        latex = ROOT.TLatex()
        latex.SetNDC()
        latex.SetTextSize(0.045)
        latex.SetTextFont(42)
        latex.DrawLatex(0.2, 0.91, "pp #rightarrow ZH #rightarrow ll + bb")
        latex.SetTextSize(0.04)
        latex.DrawLatex(0.2, 0.72, varTitles[iVar])
        latex.SetTextSize(0.035)
        latex.DrawLatex(0.65, 0.91, "#sqrt{s} = 13.6 TeV (test mode)")
        
        canvas.cd()
        lowerPad = ROOT.TPad("lowerPad", "", 0, 0, 1, 0.3)
        lowerPad.SetTopMargin(0.03)
        lowerPad.SetBottomMargin(0.3)
        lowerPad.SetLeftMargin(0.15)
        lowerPad.SetRightMargin(0.05)
        lowerPad.Draw()
        lowerPad.cd()
        
        minX = 1e9
        maxX = -1e9
        for iSample in range(nSamples):
            mb = hist_norm(iVar, iSample).GetXaxis().GetXmin()
            mx = hist_norm(iVar, iSample).GetXaxis().GetXmax()
            if mb < minX: minX = mb
            if mx > maxX: maxX = mx
        
        dummy = ROOT.TH1D("dummy", "", 10, minX, maxX)
        dummy.SetMinimum(0.5)
        dummy.SetMaximum(2.0)
        dummy.GetYaxis().SetTitle("Ratio to SM")
        dummy.GetYaxis().SetTitleSize(0.1)
        dummy.GetYaxis().SetTitleOffset(0.4)
        dummy.GetYaxis().SetLabelSize(0.08)
        dummy.GetYaxis().SetNdivisions(505)
        dummy.GetXaxis().SetTitle(varXaxis[iVar])
        dummy.GetXaxis().SetTitleSize(0.1)
        dummy.GetXaxis().SetTitleOffset(0.9)
        dummy.GetXaxis().SetLabelSize(0.08)
        dummy.Draw("AXIS")
        
        for iSample in range(nSamples - 1):
            ratioHists[iSample].Draw("HIST SAME")
        
        line = ROOT.TLine(minX, 1, maxX, 1)
        line.SetLineColor(ROOT.kBlack)
        line.SetLineStyle(2)
        line.Draw()
        
        canvas.cd()
        canvas.SaveAs("{}_distribution_norm{}.png".format(varNames[iVar], wcType))
        
        del canvas
        del dummy
        
        for iSample in range(nSamples - 1):
            del ratioHists[iSample]
    
    # Draw for non-normalized
    for iVar in range(nVars):
        # Create ratio histograms
        ratioHists = [None] * nMaxSamples
        for iSample in range(nSamples - 1):
            ratioName = "ratio_{}_{}_nonorm".format(varNames[iVar], sampleNames[iSample])
            hSM = hist_nonorm(iVar, nSamples - 1)
            hSMEFT = hist_nonorm(iVar, iSample)
            ratioHists[iSample] = hSMEFT.Clone(ratioName)
            
            for bin in range(1, hSM.GetNbinsX() + 1):
                if hSM.GetBinContent(bin) == 0:
                    ratioHists[iSample].SetBinContent(bin, 0)
            
            ratioHists[iSample].Divide(hSM)
            ratioHists[iSample].SetLineColor(colors[iSample])
            ratioHists[iSample].SetLineWidth(2)
        
        canvas = ROOT.TCanvas("canvas_{}_nonorm".format(varNames[iVar]), "", 800, 800)
        
        upperPad = ROOT.TPad("upperPad", "", 0, 0.3, 1, 1)
        upperPad.SetBottomMargin(0.03)
        upperPad.SetLeftMargin(0.15)
        upperPad.SetRightMargin(0.05)
        upperPad.Draw()
        upperPad.cd()
        
        max_val = 0
        for iSample in range(nSamples):
            currentMax = hist_nonorm(iVar, iSample).GetMaximum()
            if currentMax > max_val:
                max_val = currentMax
        
        for iSample in range(nSamples):
            h = hist_nonorm(iVar, iSample)
            h.SetLineColor(colors[iSample])
            h.SetLineWidth(2)
            h.GetYaxis().SetTitle("Events")
            h.GetYaxis().SetTitleSize(0.05)
            h.GetYaxis().SetTitleOffset(1.1)
            h.GetXaxis().SetTitle("")
            h.GetXaxis().SetLabelSize(0)
            
            if iSample == 0:
                h.SetMaximum(max_val * 1.5)
                h.Draw("HIST")
            else:
                h.Draw("HIST SAME")
        
        legend = ROOT.TLegend(0.60, 0.65, 0.83, 0.85)
        legend.SetBorderSize(0)
        legend.SetFillStyle(0)
        legend.SetTextSize(0.04)
        for iSample in range(nSamples):
            legend.AddEntry(hist_nonorm(iVar, iSample), sampleLabels[iSample], "l")
        legend.Draw()
        
        latex = ROOT.TLatex()
        latex.SetNDC()
        latex.SetTextSize(0.045)
        latex.SetTextFont(42)
        latex.DrawLatex(0.2, 0.91, "pp #rightarrow ZH #rightarrow ll + bb")
        latex.SetTextSize(0.04)
        latex.DrawLatex(0.2, 0.72, varTitles[iVar])
        latex.SetTextSize(0.035)
        latex.DrawLatex(0.65, 0.91, "#sqrt{s} = 13.6 TeV (test mode)")
        
        canvas.cd()
        lowerPad = ROOT.TPad("lowerPad", "", 0, 0, 1, 0.3)
        lowerPad.SetTopMargin(0.03)
        lowerPad.SetBottomMargin(0.3)
        lowerPad.SetLeftMargin(0.15)
        lowerPad.SetRightMargin(0.05)
        lowerPad.Draw()
        lowerPad.cd()
        
        minX = 1e9
        maxX = -1e9
        for iSample in range(nSamples):
            mb = hist_nonorm(iVar, iSample).GetXaxis().GetXmin()
            mx = hist_nonorm(iVar, iSample).GetXaxis().GetXmax()
            if mb < minX: minX = mb
            if mx > maxX: maxX = mx
        
        dummy = ROOT.TH1D("dummy", "", 10, minX, maxX)
        dummy.SetMinimum(0.5)
        dummy.SetMaximum(2.0)
        dummy.GetYaxis().SetTitle("Ratio to SM")
        dummy.GetYaxis().SetTitleSize(0.1)
        dummy.GetYaxis().SetTitleOffset(0.4)
        dummy.GetYaxis().SetLabelSize(0.08)
        dummy.GetYaxis().SetNdivisions(505)
        dummy.GetXaxis().SetTitle(varXaxis[iVar])
        dummy.GetXaxis().SetTitleSize(0.1)
        dummy.GetXaxis().SetTitleOffset(0.9)
        dummy.GetXaxis().SetLabelSize(0.08)
        dummy.Draw("AXIS")
        
        for iSample in range(nSamples - 1):
            ratioHists[iSample].Draw("HIST SAME")
        
        line = ROOT.TLine(minX, 1, maxX, 1)
        line.SetLineColor(ROOT.kBlack)
        line.SetLineStyle(2)
        line.Draw()
        
        canvas.cd()
        canvas.SaveAs("{}_distribution_nonorm{}.png".format(varNames[iVar], wcType))
        
        del canvas
        del dummy
        
        for iSample in range(nSamples - 1):
            del ratioHists[iSample]
    
    # ============================================================
    # Cleanup
    # ============================================================
    for iVar in range(nVars):
        for iSample in range(nSamples):
            # Get histogram references and delete them
            h_norm = hists_norm[iVar * nMaxSamples + iSample]
            h_nonorm = hists_nonorm[iVar * nMaxSamples + iSample]
            if h_norm:
                del h_norm
            if h_nonorm:
                del h_nonorm
    for iSample in range(nSamples):
        if h_pt_fine_norm[iSample]:
            del h_pt_fine_norm[iSample]
        if h_pt_fine_nonorm[iSample]:
            del h_pt_fine_nonorm[iSample]
        if h_pt_raw[iSample]:
            del h_pt_raw[iSample]
        if h_pt_fine_raw[iSample]:
            del h_pt_fine_raw[iSample]
    
    print("\n==========================================")
    print("Drawing complete for {}".format(wcType))
    print("==========================================")


if __name__ == "__main__":
    wcType = "HB"
    if len(sys.argv) > 1:
        wcType = sys.argv[1]
    draw_hb_hw_test(wcType)