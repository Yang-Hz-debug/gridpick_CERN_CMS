//--------------------LHEtoROOT-----------------------------------------------
// Modified for Z and H analysis - 250k events version
// Reads from cmsgrid_final.lhe (output of runcmsgrid.sh)
//----------------------------------------------------------------------------

#include <iostream>
#include <fstream>
#include <string>
#include <sstream>
#include <vector>
#include <cmath>

#include "TTree.h"
#include "TFile.h"
#include "Math/Vector4D.h"

using namespace std;

// Parameters
const char* filename  = "cmsgrid_final.lhe";  // LHE file from runcmsgrid.sh
const char* outputName = "ZH_analysis.root";  // OUTPUT ROOT FILENAME

// Particle IDs
const int Z_PDGID = 23;
const int H_PDGID = 25;

typedef ROOT::Math::LorentzVector<ROOT::Math::PxPyPzE4D<double> > LorentzVector;

// Function to calculate angle between two vectors
double CalculateAngle(const LorentzVector& v1, const LorentzVector& v2) {
    double dot = v1.Px()*v2.Px() + v1.Py()*v2.Py() + v1.Pz()*v2.Pz();
    double mag1 = sqrt(v1.Px()*v1.Px() + v1.Py()*v1.Py() + v1.Pz()*v1.Pz());
    double mag2 = sqrt(v2.Px()*v2.Px() + v2.Py()*v2.Py() + v2.Pz()*v2.Pz());
    
    // Protect against division by zero
    if (mag1 == 0 || mag2 == 0) return 0.0;
    
    double cos_theta = dot / (mag1 * mag2);
    // Handle possible floating point rounding errors
    if (cos_theta > 1.0) cos_theta = 1.0;
    if (cos_theta < -1.0) cos_theta = -1.0;
    
    return acos(cos_theta);
}

int lhetoroot_250k() {
    // Open LHE file
    ifstream myfile(filename);
    if (!myfile.is_open()) {
        cerr << "Error: Could not open LHE file: " << filename << endl;
        return 1;
    }
    
    // Create ROOT file and tree
    TFile *file = new TFile(outputName, "RECREATE");
    TTree *tree = new TTree("events", "Z and H analysis tree");
    
    // Variables for Z particle
    LorentzVector z_momentum;
    double z_px, z_py, z_pz, z_e;
    
    // Variables for H particle
    LorentzVector h_momentum;
    double h_px, h_py, h_pz, h_e;
    
    // Analysis variables
    double h_pt, h_eta, h_phi, h_mass;
    double z_pt, z_eta, z_phi, z_mass;
    double angle_zh;
    
    // Branches
    tree->Branch("z_px", &z_px, "z_px/D");
    tree->Branch("z_py", &z_py, "z_py/D");
    tree->Branch("z_pz", &z_pz, "z_pz/D");
    tree->Branch("z_e", &z_e, "z_e/D");
    tree->Branch("z_pt", &z_pt, "z_pt/D");
    tree->Branch("z_eta", &z_eta, "z_eta/D");
    tree->Branch("z_phi", &z_phi, "z_phi/D");
    tree->Branch("z_mass", &z_mass, "z_mass/D");
    
    tree->Branch("h_px", &h_px, "h_px/D");
    tree->Branch("h_py", &h_py, "h_py/D");
    tree->Branch("h_pz", &h_pz, "h_pz/D");
    tree->Branch("h_e", &h_e, "h_e/D");
    tree->Branch("h_pt", &h_pt, "h_pt/D");
    tree->Branch("h_eta", &h_eta, "h_eta/D");
    tree->Branch("h_phi", &h_phi, "h_phi/D");
    tree->Branch("h_mass", &h_mass, "h_mass/D");
    
    tree->Branch("angle_zh", &angle_zh, "angle_zh/D");
    
    string line;
    bool in_event = false;
    int event_count = 0;
    int z_count = 0, h_count = 0;
    
    while (getline(myfile, line)) {
        // Check for event start
        if (line.find("<event>") != string::npos) {
            in_event = true;
            z_momentum.SetPxPyPzE(0, 0, 0, 0);
            h_momentum.SetPxPyPzE(0, 0, 0, 0);
            z_count = 0;
            h_count = 0;
            continue;
        }
        
        // Check for event end
        if (line.find("</event>") != string::npos) {
            in_event = false;
            event_count++;
            
            // Calculate angle if both particles found
            if (z_count > 0 && h_count > 0) {
                angle_zh = CalculateAngle(z_momentum, h_momentum);
                
                // Fill tree
                z_px = z_momentum.Px();
                z_py = z_momentum.Py();
                z_pz = z_momentum.Pz();
                z_e = z_momentum.E();
                z_pt = z_momentum.Pt();
                z_eta = z_momentum.Eta();
                z_phi = z_momentum.Phi();
                z_mass = z_momentum.M();
                
                h_px = h_momentum.Px();
                h_py = h_momentum.Py();
                h_pz = h_momentum.Pz();
                h_e = h_momentum.E();
                h_pt = h_momentum.Pt();
                h_eta = h_momentum.Eta();
                h_phi = h_momentum.Phi();
                h_mass = h_momentum.M();
                
                tree->Fill();
            }
            continue;
        }
        
        // Process particles in event
        if (in_event) {
            // Skip non-particle lines
            if (line.empty() || line[0] == '#' || line.find("</event>") != string::npos) 
                continue;
            
            // Check if this is the event info line
            istringstream iss(line);
            vector<double> values;
            double val;
            
            while (iss >> val) {
                values.push_back(val);
            }
            
            // Particle lines have 13 values: 
            // [0]pdgid, [1]status, [2]mother1, [3]mother2, [4]color1, [5]color2, 
            // [6]px, [7]py, [8]pz, [9]E, [10]mass, [11]lifetime, [12]spin
            if (values.size() != 13) continue;
            
            int pdgid = static_cast<int>(values[0]);
            int status = static_cast<int>(values[1]);
            
            // Only consider intermediate particles (status = 2)
            if (status != 2) continue;
            
            // Get Z particle
            if (pdgid == Z_PDGID) {
                z_momentum.SetPx(values[6]);
                z_momentum.SetPy(values[7]);
                z_momentum.SetPz(values[8]);
                z_momentum.SetE(values[9]);
                z_count++;
            }
            
            // Get H particle
            if (pdgid == H_PDGID) {
                h_momentum.SetPx(values[6]);
                h_momentum.SetPy(values[7]);
                h_momentum.SetPz(values[8]);
                h_momentum.SetE(values[9]);
                h_count++;
            }
        }
    }
    
    // Save and close
    tree->Write();
    file->Close();
    myfile.close();
    
    cout << "Conversion complete!" << endl;
    cout << "Processed " << event_count << " events" << endl;
    cout << "Found " << tree->GetEntries() << " events with both Z and H" << endl;
    
    return 0;
}