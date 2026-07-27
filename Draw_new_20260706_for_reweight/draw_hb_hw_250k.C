#include <TFile.h>
#include <TTree.h>
#include <TH1D.h>
#include <TCanvas.h>
#include <TLegend.h>
#include <TPad.h>
#include <TLine.h>
#include <TStyle.h>
#include <TMath.h>
#include <TLorentzVector.h>
#include <TVector3.h>
#include <iostream>
#include <fstream>
#include <iomanip>

void draw_hb_hw_250k(const TString& wcType = "HB") {
    // Set style
    gStyle->SetOptStat(0);
    gStyle->SetPadTickY(1);
    gStyle->SetPadTickX(1);
    
    const double luminosity = 26671.7; // pb^-1 (2022postEE)
    const int nMaxSamples = 10; // maximum number of samples
    
    // ============================================================
    // Define samples: select HB or HW
    // ============================================================
    TString prefix = "ZH_Hto2B_Zto2L_SMEFTsim_topU3l";
    
    int nSamples = 0;
    TString sampleNames[nMaxSamples];
    TString sampleLabels[nMaxSamples];
    double crossSections[nMaxSamples];
    int colors[nMaxSamples];
    
    if (wcType == "HB") {
        nSamples = 5;
        sampleNames[0] = prefix + "_HB0p9";    sampleLabels[0] = "SMEFT c_{HB} = 0.9";
        sampleNames[1] = prefix + "_HB0p45";   sampleLabels[1] = "SMEFT c_{HB} = 0.45";
        sampleNames[2] = prefix + "_HB0p18";   sampleLabels[2] = "SMEFT c_{HB} = 0.18";
        sampleNames[3] = prefix + "_HB1p35";   sampleLabels[3] = "SMEFT c_{HB} = 1.35";
        sampleNames[4] = prefix + "_SM";       sampleLabels[4] = "SM prediction";
        crossSections[0] = 0.08099259;
        crossSections[1] = 0.07784847;
        crossSections[2] = 0.07583739;
        crossSections[3] = 0.08560407;
        crossSections[4] = 0.07458968;
        colors[0] = kRed+1;
        colors[1] = kGreen+2;
        colors[2] = kBlue+2;
        colors[3] = kMagenta+2;
        colors[4] = kBlack;
    } else if (wcType == "HW") {
        nSamples = 3;
        sampleNames[0] = prefix + "_HW0p4";    sampleLabels[0] = "SMEFT c_{HW} = 0.4";
        sampleNames[1] = prefix + "_HW0p16";   sampleLabels[1] = "SMEFT c_{HW} = 0.16";
        sampleNames[2] = prefix + "_SM";       sampleLabels[2] = "SM prediction";
        crossSections[0] = 0.09886869;
        crossSections[1] = 0.08344996;
        crossSections[2] = 0.07458968;
        colors[0] = kRed+1;
        colors[1] = kGreen+2;
        colors[2] = kBlack;
    } else {
        cout << "Error: wcType must be HB or HW" << endl;
        return;
    }
    
    // ============================================================
    // Histogram settings
    // ============================================================
    const int nVars = 4;
    const char* varNames[nVars] = {"angle_zh", "h_pt", "h_eta", "theta_h_inZRest"};
    const char* varTitles[nVars] = {
        "#theta_{ZH} distribution", 
        "Higgs p_{T} distribution", 
        "Higgs #eta distribution",
        "#theta_{H} in Z rest frame"
    };
    const char* varXaxis[nVars] = {
        "#theta_{ZH} [rad]", 
        "p_{T}^{H} [GeV]", 
        "#eta^{H}",
        "#theta_{H} [rad]"
    };
    
    // Binning
    const int nBins[nVars] = {20, 5, 20, 20};
    double xMin[nVars] = {0, 0, -5, 0};
    double xMax[nVars] = {TMath::Pi(), 500, 5, TMath::Pi()};
    
    // Custom bin edges for h_pt (5 bins, last bin >=250 -> use 999999 as upper edge)
    const int nPlotPtBins = 5;
    const double h_pt_bins[6] = {0, 50, 100, 150, 250, 999999};
    
    // Fine binning for h_pt ratio output: every 10 GeV, last bin >=490
    const int nFinePtBins = 50;
    const double h_pt_fine_bins[51] = {
        0, 10, 20, 30, 40, 50, 60, 70, 80, 90,
        100, 110, 120, 130, 140, 150, 160, 170, 180, 190,
        200, 210, 220, 230, 240, 250, 260, 270, 280, 290,
        300, 310, 320, 330, 340, 350, 360, 370, 380, 390,
        400, 410, 420, 430, 440, 450, 460, 470, 480, 490,
        999999  // last bin: >= 490
    };
    
    // Arrays to store actual number of events
    int nEventsActual[nMaxSamples];
    for (int i = 0; i < nMaxSamples; i++) nEventsActual[i] = 0;
    
    // ============================================================
    // Create histograms
    // ============================================================
    // Use 2D indices: [iVar * nMaxSamples + iSample]
    TH1D* hists_nonorm[nVars * nMaxSamples];
    TH1D* hists_norm[nVars * nMaxSamples];
    
    // Fine pT histograms
    TH1D* h_pt_fine_norm[nMaxSamples];
    TH1D* h_pt_fine_nonorm[nMaxSamples];
    
    // Raw event counts per bin (before scaling)
    TH1D* h_pt_raw[nMaxSamples];
    TH1D* h_pt_fine_raw[nMaxSamples];
    
    auto hist_norm = [&](int iVar, int iSample) -> TH1D*& { return hists_norm[iVar * nMaxSamples + iSample]; };
    auto hist_nonorm = [&](int iVar, int iSample) -> TH1D*& { return hists_nonorm[iVar * nMaxSamples + iSample]; };
    
    for (int iVar = 0; iVar < nVars; iVar++) {
        for (int iSample = 0; iSample < nSamples; iSample++) {
            // Normalized
            TString h_norm_name = Form("%s_%s_norm", varNames[iVar], sampleNames[iSample].Data());
            if (strcmp(varNames[iVar], "h_pt") == 0) {
                hist_norm(iVar, iSample) = new TH1D(h_norm_name, "", nPlotPtBins, h_pt_bins);
            } else {
                hist_norm(iVar, iSample) = new TH1D(h_norm_name, "", nBins[iVar], xMin[iVar], xMax[iVar]);
            }
            hist_norm(iVar, iSample)->Sumw2();
            
            // Non-normalized
            TString h_nonorm_name = Form("%s_%s_nonorm", varNames[iVar], sampleNames[iSample].Data());
            if (strcmp(varNames[iVar], "h_pt") == 0) {
                hist_nonorm(iVar, iSample) = new TH1D(h_nonorm_name, "", nPlotPtBins, h_pt_bins);
            } else {
                hist_nonorm(iVar, iSample) = new TH1D(h_nonorm_name, "", nBins[iVar], xMin[iVar], xMax[iVar]);
            }
            hist_nonorm(iVar, iSample)->Sumw2();
        }
    }
    
    // Fine pT histograms (variable bin edges) and raw count histograms
    for (int iSample = 0; iSample < nSamples; iSample++) {
        TString h_fine_norm_name = Form("h_pt_fine_%s_norm", sampleNames[iSample].Data());
        h_pt_fine_norm[iSample] = new TH1D(h_fine_norm_name, "", nFinePtBins, h_pt_fine_bins);
        h_pt_fine_norm[iSample]->Sumw2();
        
        TString h_fine_nonorm_name = Form("h_pt_fine_%s_nonorm", sampleNames[iSample].Data());
        h_pt_fine_nonorm[iSample] = new TH1D(h_fine_nonorm_name, "", nFinePtBins, h_pt_fine_bins);
        h_pt_fine_nonorm[iSample]->Sumw2();
        
        // Raw event counts
        TString h_raw_name = Form("h_pt_raw_%s", sampleNames[iSample].Data());
        h_pt_raw[iSample] = new TH1D(h_raw_name, "", nPlotPtBins, h_pt_bins);
        
        TString h_fine_raw_name = Form("h_pt_fine_raw_%s", sampleNames[iSample].Data());
        h_pt_fine_raw[iSample] = new TH1D(h_fine_raw_name, "", nFinePtBins, h_pt_fine_bins);
    }
    
    // ============================================================
    // Fill histograms
    // ============================================================
    for (int iSample = 0; iSample < nSamples; iSample++) {
        TString fileName = Form("%s/ZH_analysis.root", sampleNames[iSample].Data());
        TFile* file = TFile::Open(fileName);
        if (!file || file->IsZombie()) {
            cout << "Error: Could not open file " << fileName << endl;
            continue;
        }
        
        TTree* tree = (TTree*)file->Get("events");
        if (!tree) {
            cout << "Error: Could not find tree in file " << fileName << endl;
            file->Close();
            continue;
        }
        
        double angle_zh, h_pt, h_eta;
        double z_px, z_py, z_pz, z_e;
        double h_px, h_py, h_pz, h_e;
        
        tree->SetBranchAddress("angle_zh", &angle_zh);
        tree->SetBranchAddress("h_pt", &h_pt);
        tree->SetBranchAddress("h_eta", &h_eta);
        tree->SetBranchAddress("z_px", &z_px);
        tree->SetBranchAddress("z_py", &z_py);
        tree->SetBranchAddress("z_pz", &z_pz);
        tree->SetBranchAddress("z_e", &z_e);
        tree->SetBranchAddress("h_px", &h_px);
        tree->SetBranchAddress("h_py", &h_py);
        tree->SetBranchAddress("h_pz", &h_pz);
        tree->SetBranchAddress("h_e", &h_e);
        
        nEventsActual[iSample] = tree->GetEntries();
        cout << "Sample " << sampleNames[iSample] << " has " << nEventsActual[iSample] << " events" << endl;
        
        for (int iEntry = 0; iEntry < nEventsActual[iSample]; iEntry++) {
            tree->GetEntry(iEntry);
            
            TLorentzVector Z_vec;
            Z_vec.SetPxPyPzE(z_px, z_py, z_pz, z_e);
            TLorentzVector H_vec;
            H_vec.SetPxPyPzE(h_px, h_py, h_pz, h_e);
            
            double theta_h_inZRest = 0.0;
            if (Z_vec.P() > 1e-6) {
                TVector3 boost_vector = Z_vec.BoostVector();
                TLorentzVector H_vec_boosted = H_vec;
                H_vec_boosted.Boost(-boost_vector);
                theta_h_inZRest = H_vec_boosted.Theta();
            }
            
            hist_norm(0, iSample)->Fill(angle_zh);
            hist_norm(1, iSample)->Fill(h_pt);
            hist_norm(2, iSample)->Fill(h_eta);
            hist_norm(3, iSample)->Fill(theta_h_inZRest);
            
            hist_nonorm(0, iSample)->Fill(angle_zh);
            hist_nonorm(1, iSample)->Fill(h_pt);
            hist_nonorm(2, iSample)->Fill(h_eta);
            hist_nonorm(3, iSample)->Fill(theta_h_inZRest);
            
            h_pt_fine_norm[iSample]->Fill(h_pt);
            h_pt_fine_nonorm[iSample]->Fill(h_pt);
            
            // Raw counts (before scaling)
            h_pt_raw[iSample]->Fill(h_pt);
            h_pt_fine_raw[iSample]->Fill(h_pt);
        }
        
        file->Close();
    }
    
    // Find minimum number of events
    int min_events = nEventsActual[0];
    for (int i = 1; i < nSamples; i++) {
        if (nEventsActual[i] < min_events) min_events = nEventsActual[i];
    }
    cout << "Minimum number of events for non-norm scaling: " << min_events << endl;
    
    // ============================================================
    // Scale histograms
    // ============================================================
    for (int iVar = 0; iVar < nVars; iVar++) {
        for (int iSample = 0; iSample < nSamples; iSample++) {
            double scale_norm = crossSections[iSample] * luminosity / nEventsActual[iSample];
            hist_norm(iVar, iSample)->Scale(scale_norm);
            
            double scale_nonorm = (double)min_events / nEventsActual[iSample];
            hist_nonorm(iVar, iSample)->Scale(scale_nonorm);
        }
    }
    
    for (int iSample = 0; iSample < nSamples; iSample++) {
        double scale_norm = crossSections[iSample] * luminosity / nEventsActual[iSample];
        h_pt_fine_norm[iSample]->Scale(scale_norm);
        
        double scale_nonorm = (double)min_events / nEventsActual[iSample];
        h_pt_fine_nonorm[iSample]->Scale(scale_nonorm);
    }
    
    // ============================================================
    // Output ratio values + event counts per pT bin
    // ============================================================
    int smIndex = nSamples - 1;
    
    // Write ratio output to file
    auto writeRatioOutput = [&](const TString& suffix,
                                TH1D* hists_pt[nMaxSamples],
                                TH1D* hists_pt_fine[nMaxSamples],
                                TH1D* hists_pt_raw_local[nMaxSamples],
                                TH1D* hists_pt_fine_raw_local[nMaxSamples]) {
        TString ratioFileName = Form("ratio_hpt_%s_%s.txt", wcType.Data(), suffix.Data());
        ofstream ratioFile(ratioFileName.Data());
        ratioFile << "# Higgs pT bin ratio (SMEFT / SM) for " << wcType << " - " << suffix << endl;
        ratioFile << "# --------------------------------------------------" << endl;
        
        // --- Plotting pT bins ---
        ratioFile << "\n#=== Per plotting pT bins ===" << endl;
        ratioFile << "# bin_low  bin_high";
        for (int iSample = 0; iSample < nSamples; iSample++) {
            ratioFile << Form("  nevt_%s", sampleNames[iSample].Data());
        }
        ratioFile << "  ||";
        for (int iSample = 0; iSample < nSamples - 1; iSample++) {
            ratioFile << "  ratio_" << sampleNames[iSample];
        }
        ratioFile << endl;
        
        for (int bin = 1; bin <= nPlotPtBins; bin++) {
            double binLow = hists_pt[0]->GetXaxis()->GetBinLowEdge(bin);
            double binUp  = hists_pt[0]->GetXaxis()->GetBinUpEdge(bin);
            ratioFile << Form(" %7.0f  %7.0f", binLow, binUp);
            for (int iSample = 0; iSample < nSamples; iSample++) {
                ratioFile << Form("  %8.0f", hists_pt_raw_local[iSample]->GetBinContent(bin));
            }
            ratioFile << "  ||";
            for (int iSample = 0; iSample < nSamples - 1; iSample++) {
                double nom = hists_pt[iSample]->GetBinContent(bin);
                double denom = hists_pt[smIndex]->GetBinContent(bin);
                if (denom > 0) {
                    ratioFile << Form("  %8.5f", nom / denom);
                } else {
                    ratioFile << "   -----";
                }
            }
            ratioFile << endl;
        }
        
        // --- 10 GeV bins ---
        ratioFile << "\n#=== Per 10 GeV bins (last bin >=490) ===" << endl;
        ratioFile << "# bin_low  bin_high";
        for (int iSample = 0; iSample < nSamples; iSample++) {
            ratioFile << Form("  nevt_%s", sampleNames[iSample].Data());
        }
        ratioFile << "  ||";
        for (int iSample = 0; iSample < nSamples - 1; iSample++) {
            ratioFile << "  ratio_" << sampleNames[iSample];
        }
        ratioFile << endl;
        
        for (int bin = 1; bin <= nFinePtBins; bin++) {
            double binLow = hists_pt_fine[0]->GetXaxis()->GetBinLowEdge(bin);
            double binUp  = hists_pt_fine[0]->GetXaxis()->GetBinUpEdge(bin);
            ratioFile << Form(" %7.0f  %7.0f", binLow, binUp);
            for (int iSample = 0; iSample < nSamples; iSample++) {
                ratioFile << Form("  %8.0f", hists_pt_fine_raw_local[iSample]->GetBinContent(bin));
            }
            ratioFile << "  ||";
            for (int iSample = 0; iSample < nSamples - 1; iSample++) {
                double nom = hists_pt_fine[iSample]->GetBinContent(bin);
                double denom = hists_pt_fine[smIndex]->GetBinContent(bin);
                if (denom > 0) {
                    ratioFile << Form("  %8.5f", nom / denom);
                } else {
                    ratioFile << "   -----";
                }
            }
            ratioFile << endl;
        }
        
        ratioFile.close();
        cout << "Written ratio file: " << ratioFileName << endl;
    };
    
    // Build pT histogram arrays for the lambda
    TH1D* plot_hists_pt_norm[nMaxSamples];
    TH1D* plot_hists_pt_nonorm[nMaxSamples];
    for (int i = 0; i < nSamples; i++) {
        plot_hists_pt_norm[i] = hist_norm(1, i);
        plot_hists_pt_nonorm[i] = hist_nonorm(1, i);
    }
    
    writeRatioOutput("norm", plot_hists_pt_norm, h_pt_fine_norm, h_pt_raw, h_pt_fine_raw);
    writeRatioOutput("nonorm", plot_hists_pt_nonorm, h_pt_fine_nonorm, h_pt_raw, h_pt_fine_raw);
    
    // ============================================================
    // Drawing (inline for each norm/nonorm case)
    // ============================================================
    // Draw for normalized
    for (int iVar = 0; iVar < nVars; iVar++) {
        // Create ratio histograms
        TH1D* ratioHists[nMaxSamples];
        for (int iSample = 0; iSample < nSamples - 1; iSample++) {
            TString ratioName = Form("ratio_%s_%s_norm", varNames[iVar], sampleNames[iSample].Data());
            TH1D* hSM = hist_norm(iVar, nSamples - 1);
            TH1D* hSMEFT = hist_norm(iVar, iSample);
            ratioHists[iSample] = (TH1D*)hSMEFT->Clone(ratioName);
            
            for (int bin = 1; bin <= hSM->GetNbinsX(); bin++) {
                if (hSM->GetBinContent(bin) == 0) {
                    ratioHists[iSample]->SetBinContent(bin, 0);
                }
            }
            
            ratioHists[iSample]->Divide(hSM);
            ratioHists[iSample]->SetLineColor(colors[iSample]);
            ratioHists[iSample]->SetLineWidth(2);
        }
        
        TCanvas* canvas = new TCanvas(Form("canvas_%s_norm", varNames[iVar]), "", 800, 800);
        
        TPad* upperPad = new TPad("upperPad", "", 0, 0.3, 1, 1);
        upperPad->SetBottomMargin(0.03);
        upperPad->SetLeftMargin(0.15);
        upperPad->SetRightMargin(0.05);
        upperPad->Draw();
        upperPad->cd();
        
        double max = 0;
        for (int iSample = 0; iSample < nSamples; iSample++) {
            double currentMax = hist_norm(iVar, iSample)->GetMaximum();
            if (currentMax > max) max = currentMax;
        }
        
        for (int iSample = 0; iSample < nSamples; iSample++) {
            TH1D* h = hist_norm(iVar, iSample);
            h->SetLineColor(colors[iSample]);
            h->SetLineWidth(2);
            h->GetYaxis()->SetTitle("Events");
            h->GetYaxis()->SetTitleSize(0.05);
            h->GetYaxis()->SetTitleOffset(1.1);
            h->GetXaxis()->SetTitle("");
            h->GetXaxis()->SetLabelSize(0);
            
            if (iSample == 0) {
                h->SetMaximum(max * 1.5);
                h->Draw("HIST");
            } else {
                h->Draw("HIST SAME");
            }
        }
        
        TLegend* legend = new TLegend(0.60, 0.65, 0.83, 0.85);
        legend->SetBorderSize(0);
        legend->SetFillStyle(0);
        legend->SetTextSize(0.04);
        for (int iSample = 0; iSample < nSamples; iSample++) {
            legend->AddEntry(hist_norm(iVar, iSample), sampleLabels[iSample], "l");
        }
        legend->Draw();
        
        TLatex latex;
        latex.SetNDC();
        latex.SetTextSize(0.045);
        latex.SetTextFont(42);
        latex.DrawLatex(0.2, 0.91, "pp #rightarrow ZH #rightarrow ll + bb");
        latex.SetTextSize(0.04);
        latex.DrawLatex(0.2, 0.72, varTitles[iVar]);
        latex.SetTextSize(0.035);
        latex.DrawLatex(0.65, 0.91, "#sqrt{s} = 13.6 TeV, 250k events");
        
        canvas->cd();
        TPad* lowerPad = new TPad("lowerPad", "", 0, 0, 1, 0.3);
        lowerPad->SetTopMargin(0.03);
        lowerPad->SetBottomMargin(0.3);
        lowerPad->SetLeftMargin(0.15);
        lowerPad->SetRightMargin(0.05);
        lowerPad->Draw();
        lowerPad->cd();
        
        double minX = 1e9, maxX = -1e9;
        for (int iSample = 0; iSample < nSamples; iSample++) {
            double mb = hist_norm(iVar, iSample)->GetXaxis()->GetXmin();
            double mx = hist_norm(iVar, iSample)->GetXaxis()->GetXmax();
            if (mb < minX) minX = mb;
            if (mx > maxX) maxX = mx;
        }
        
        TH1D* dummy = new TH1D("dummy", "", 10, minX, maxX);
        dummy->SetMinimum(0.5);
        dummy->SetMaximum(2.0);
        dummy->GetYaxis()->SetTitle("Ratio to SM");
        dummy->GetYaxis()->SetTitleSize(0.1);
        dummy->GetYaxis()->SetTitleOffset(0.4);
        dummy->GetYaxis()->SetLabelSize(0.08);
        dummy->GetYaxis()->SetNdivisions(505);
        dummy->GetXaxis()->SetTitle(varXaxis[iVar]);
        dummy->GetXaxis()->SetTitleSize(0.1);
        dummy->GetXaxis()->SetTitleOffset(0.9);
        dummy->GetXaxis()->SetLabelSize(0.08);
        dummy->Draw("AXIS");
        
        for (int iSample = 0; iSample < nSamples - 1; iSample++) {
            ratioHists[iSample]->Draw("HIST SAME");
        }
        
        TLine* line = new TLine(minX, 1, maxX, 1);
        line->SetLineColor(kBlack);
        line->SetLineStyle(2);
        line->Draw();
        
        canvas->cd();
        canvas->SaveAs(Form("%s_distribution_norm%s.png", varNames[iVar], wcType.Data()));
        
        delete canvas;
        delete dummy;
        
        for (int iSample = 0; iSample < nSamples - 1; iSample++) {
            delete ratioHists[iSample];
        }
    }
    
    // Draw for non-normalized
    for (int iVar = 0; iVar < nVars; iVar++) {
        // Create ratio histograms
        TH1D* ratioHists[nMaxSamples];
        for (int iSample = 0; iSample < nSamples - 1; iSample++) {
            TString ratioName = Form("ratio_%s_%s_nonorm", varNames[iVar], sampleNames[iSample].Data());
            TH1D* hSM = hist_nonorm(iVar, nSamples - 1);
            TH1D* hSMEFT = hist_nonorm(iVar, iSample);
            ratioHists[iSample] = (TH1D*)hSMEFT->Clone(ratioName);
            
            for (int bin = 1; bin <= hSM->GetNbinsX(); bin++) {
                if (hSM->GetBinContent(bin) == 0) {
                    ratioHists[iSample]->SetBinContent(bin, 0);
                }
            }
            
            ratioHists[iSample]->Divide(hSM);
            ratioHists[iSample]->SetLineColor(colors[iSample]);
            ratioHists[iSample]->SetLineWidth(2);
        }
        
        TCanvas* canvas = new TCanvas(Form("canvas_%s_nonorm", varNames[iVar]), "", 800, 800);
        
        TPad* upperPad = new TPad("upperPad", "", 0, 0.3, 1, 1);
        upperPad->SetBottomMargin(0.03);
        upperPad->SetLeftMargin(0.15);
        upperPad->SetRightMargin(0.05);
        upperPad->Draw();
        upperPad->cd();
        
        double max = 0;
        for (int iSample = 0; iSample < nSamples; iSample++) {
            double currentMax = hist_nonorm(iVar, iSample)->GetMaximum();
            if (currentMax > max) max = currentMax;
        }
        
        for (int iSample = 0; iSample < nSamples; iSample++) {
            TH1D* h = hist_nonorm(iVar, iSample);
            h->SetLineColor(colors[iSample]);
            h->SetLineWidth(2);
            h->GetYaxis()->SetTitle("Events");
            h->GetYaxis()->SetTitleSize(0.05);
            h->GetYaxis()->SetTitleOffset(1.1);
            h->GetXaxis()->SetTitle("");
            h->GetXaxis()->SetLabelSize(0);
            
            if (iSample == 0) {
                h->SetMaximum(max * 1.5);
                h->Draw("HIST");
            } else {
                h->Draw("HIST SAME");
            }
        }
        
        TLegend* legend = new TLegend(0.60, 0.65, 0.83, 0.85);
        legend->SetBorderSize(0);
        legend->SetFillStyle(0);
        legend->SetTextSize(0.04);
        for (int iSample = 0; iSample < nSamples; iSample++) {
            legend->AddEntry(hist_nonorm(iVar, iSample), sampleLabels[iSample], "l");
        }
        legend->Draw();
        
        TLatex latex;
        latex.SetNDC();
        latex.SetTextSize(0.045);
        latex.SetTextFont(42);
        latex.DrawLatex(0.2, 0.91, "pp #rightarrow ZH #rightarrow ll + bb");
        latex.SetTextSize(0.04);
        latex.DrawLatex(0.2, 0.72, varTitles[iVar]);
        latex.SetTextSize(0.035);
        latex.DrawLatex(0.65, 0.91, "#sqrt{s} = 13.6 TeV, 250k events");
        
        canvas->cd();
        TPad* lowerPad = new TPad("lowerPad", "", 0, 0, 1, 0.3);
        lowerPad->SetTopMargin(0.03);
        lowerPad->SetBottomMargin(0.3);
        lowerPad->SetLeftMargin(0.15);
        lowerPad->SetRightMargin(0.05);
        lowerPad->Draw();
        lowerPad->cd();
        
        double minX = 1e9, maxX = -1e9;
        for (int iSample = 0; iSample < nSamples; iSample++) {
            double mb = hist_nonorm(iVar, iSample)->GetXaxis()->GetXmin();
            double mx = hist_nonorm(iVar, iSample)->GetXaxis()->GetXmax();
            if (mb < minX) minX = mb;
            if (mx > maxX) maxX = mx;
        }
        
        TH1D* dummy = new TH1D("dummy", "", 10, minX, maxX);
        dummy->SetMinimum(0.5);
        dummy->SetMaximum(2.0);
        dummy->GetYaxis()->SetTitle("Ratio to SM");
        dummy->GetYaxis()->SetTitleSize(0.1);
        dummy->GetYaxis()->SetTitleOffset(0.4);
        dummy->GetYaxis()->SetLabelSize(0.08);
        dummy->GetYaxis()->SetNdivisions(505);
        dummy->GetXaxis()->SetTitle(varXaxis[iVar]);
        dummy->GetXaxis()->SetTitleSize(0.1);
        dummy->GetXaxis()->SetTitleOffset(0.9);
        dummy->GetXaxis()->SetLabelSize(0.08);
        dummy->Draw("AXIS");
        
        for (int iSample = 0; iSample < nSamples - 1; iSample++) {
            ratioHists[iSample]->Draw("HIST SAME");
        }
        
        TLine* line = new TLine(minX, 1, maxX, 1);
        line->SetLineColor(kBlack);
        line->SetLineStyle(2);
        line->Draw();
        
        canvas->cd();
        canvas->SaveAs(Form("%s_distribution_nonorm%s.png", varNames[iVar], wcType.Data()));
        
        delete canvas;
        delete dummy;
        
        for (int iSample = 0; iSample < nSamples - 1; iSample++) {
            delete ratioHists[iSample];
        }
    }
    
    // ============================================================
    // Cleanup
    // ============================================================
    for (int iVar = 0; iVar < nVars; iVar++) {
        for (int iSample = 0; iSample < nSamples; iSample++) {
            delete hist_norm(iVar, iSample);
            delete hist_nonorm(iVar, iSample);
        }
    }
    for (int iSample = 0; iSample < nSamples; iSample++) {
        delete h_pt_fine_norm[iSample];
        delete h_pt_fine_nonorm[iSample];
        delete h_pt_raw[iSample];
        delete h_pt_fine_raw[iSample];
    }
    
    cout << "\n==========================================" << endl;
    cout << "Drawing complete for " << wcType << endl;
    cout << "==========================================" << endl;
}