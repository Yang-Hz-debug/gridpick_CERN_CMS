# #!/usr/bin/env python3
# #--------------------LHEtoROOT-----------------------------------------------
# # Python equivalent of lhetoroot_250k.C
# # Modified for testing: limited to MAX_EVENTS events to avoid memory explosion
# # Reads from cmsgrid_final.lhe (output of runcmsgrid.sh)
# #----------------------------------------------------------------------------

# import sys
# import math
# import ROOT

# # Limit for testing - only process this many events
# MAX_EVENTS = 20

# # Parameters
# filename   = "cmsgrid_final.lhe"  # LHE file from runcmsgrid.sh
# outputName = "ZH_analysis.root"    # OUTPUT ROOT FILENAME

# # Particle IDs
# Z_PDGID = 23
# H_PDGID = 25

# def calculate_angle(v1, v2):
#     """Calculate angle between two LorentzVectors"""
#     dot = v1.Px() * v2.Px() + v1.Py() * v2.Py() + v1.Pz() * v2.Pz()
#     mag1 = math.sqrt(v1.Px()**2 + v1.Py()**2 + v1.Pz()**2)
#     mag2 = math.sqrt(v2.Px()**2 + v2.Py()**2 + v2.Pz()**2)
    
#     if mag1 == 0 or mag2 == 0:
#         return 0.0
    
#     cos_theta = dot / (mag1 * mag2)
#     cos_theta = max(-1.0, min(1.0, cos_theta))
#     return math.acos(cos_theta)


# def lhetoroot_test():
#     # Open LHE file
#     try:
#         myfile = open(filename, 'r')
#     except IOError:
#         print("Error: Could not open LHE file: {}".format(filename))
#         return 1
    
#     # Create ROOT file and tree
#     outfile = ROOT.TFile(outputName, "RECREATE")
#     tree = ROOT.TTree("events", "Z and H analysis tree")
    
#     # Variables for Z particle
#     z_px = ROOT.Double(0.0)
#     z_py = ROOT.Double(0.0)
#     z_pz = ROOT.Double(0.0)
#     z_e  = ROOT.Double(0.0)
    
#     # Variables for H particle
#     h_px = ROOT.Double(0.0)
#     h_py = ROOT.Double(0.0)
#     h_pz = ROOT.Double(0.0)
#     h_e  = ROOT.Double(0.0)
    
#     # Analysis variables
#     h_pt = ROOT.Double(0.0)
#     h_eta = ROOT.Double(0.0)
#     h_phi = ROOT.Double(0.0)
#     h_mass = ROOT.Double(0.0)
#     z_pt = ROOT.Double(0.0)
#     z_eta = ROOT.Double(0.0)
#     z_phi = ROOT.Double(0.0)
#     z_mass = ROOT.Double(0.0)
#     angle_zh = ROOT.Double(0.0)
    
#     # Branches
#     tree.Branch("z_px", z_px, "z_px/D")
#     tree.Branch("z_py", z_py, "z_py/D")
#     tree.Branch("z_pz", z_pz, "z_pz/D")
#     tree.Branch("z_e", z_e, "z_e/D")
#     tree.Branch("z_pt", z_pt, "z_pt/D")
#     tree.Branch("z_eta", z_eta, "z_eta/D")
#     tree.Branch("z_phi", z_phi, "z_phi/D")
#     tree.Branch("z_mass", z_mass, "z_mass/D")
    
#     tree.Branch("h_px", h_px, "h_px/D")
#     tree.Branch("h_py", h_py, "h_py/D")
#     tree.Branch("h_pz", h_pz, "h_pz/D")
#     tree.Branch("h_e", h_e, "h_e/D")
#     tree.Branch("h_pt", h_pt, "h_pt/D")
#     tree.Branch("h_eta", h_eta, "h_eta/D")
#     tree.Branch("h_phi", h_phi, "h_phi/D")
#     tree.Branch("h_mass", h_mass, "h_mass/D")
    
#     tree.Branch("angle_zh", angle_zh, "angle_zh/D")
    
#     in_event = False
#     event_count = 0
#     z_count = 0
#     h_count = 0
    
#     z_momentum = ROOT.TLorentzVector()
#     h_momentum = ROOT.TLorentzVector()
    
#     for line in myfile:
#         # Check for event start
#         if "<event>" in line:
#             in_event = True
#             z_momentum.SetPxPyPzE(0, 0, 0, 0)
#             h_momentum.SetPxPyPzE(0, 0, 0, 0)
#             z_count = 0
#             h_count = 0
#             continue
        
#         # Check for event end
#         if "</event>" in line:
#             in_event = False
#             event_count += 1
            
#             # Calculate angle if both particles found
#             if z_count > 0 and h_count > 0:
#                 angle_zh_value = calculate_angle(z_momentum, h_momentum)
                
#                 # Fill tree
#                 z_px.value = z_momentum.Px()
#                 z_py.value = z_momentum.Py()
#                 z_pz.value = z_momentum.Pz()
#                 z_e.value = z_momentum.E()
#                 z_pt.value = z_momentum.Pt()
#                 z_eta.value = z_momentum.Eta()
#                 z_phi.value = z_momentum.Phi()
#                 z_mass.value = z_momentum.M()
                
#                 h_px.value = h_momentum.Px()
#                 h_py.value = h_momentum.Py()
#                 h_pz.value = h_momentum.Pz()
#                 h_e.value = h_momentum.E()
#                 h_pt.value = h_momentum.Pt()
#                 h_eta.value = h_momentum.Eta()
#                 h_phi.value = h_momentum.Phi()
#                 h_mass.value = h_momentum.M()
                
#                 angle_zh.value = angle_zh_value
                
#                 tree.Fill()
            
#             # Check if we've reached the maximum number of events
#             if event_count >= MAX_EVENTS:
#                 break
#             continue
        
#         # Process particles in event
#         if in_event:
#             if not line.strip() or line[0] == '#':
#                 continue
            
#             parts = line.strip().split()
#             if len(parts) != 13:
#                 continue
            
#             values = [float(x) for x in parts]
            
#             pdgid = int(values[0])
#             status = int(values[1])
            
#             # Only consider intermediate particles (status = 2)
#             if status != 2:
#                 continue
            
#             # Get Z particle
#             if pdgid == Z_PDGID:
#                 z_momentum.SetPx(values[6])
#                 z_momentum.SetPy(values[7])
#                 z_momentum.SetPz(values[8])
#                 z_momentum.SetE(values[9])
#                 z_count += 1
            
#             # Get H particle
#             if pdgid == H_PDGID:
#                 h_momentum.SetPx(values[6])
#                 h_momentum.SetPy(values[7])
#                 h_momentum.SetPz(values[8])
#                 h_momentum.SetE(values[9])
#                 h_count += 1
    
#     myfile.close()
    
#     # Save and close
#     outfile.Write()
#     outfile.Close()
    
#     print("Conversion complete! (test mode: max {} events)".format(MAX_EVENTS))
#     print("Processed {} events".format(event_count))
#     print("Found {} events with both Z and H".format(tree.GetEntries()))
    
#     return 0


# if __name__ == "__main__":
#     sys.exit(lhetoroot_test())

#!/usr/bin/env python3
#--------------------LHEtoROOT-----------------------------------------------
# Python equivalent of lhetoroot_250k.C
# Modified for testing: limited to MAX_EVENTS events to avoid memory explosion
# Reads from cmsgrid_final.lhe (output of runcmsgrid.sh)
#----------------------------------------------------------------------------

import sys
import math
import ROOT
from array import array

# Limit for testing - only process this many events
MAX_EVENTS = 99999999999999999

# Parameters
filename   = "cmsgrid_final.lhe"  # LHE file from runcmsgrid.sh
outputName = "ZH_analysis.root"    # OUTPUT ROOT FILENAME

# Particle IDs
Z_PDGID = 23
H_PDGID = 25

def calculate_angle(v1, v2):
    """Calculate angle between two LorentzVectors"""
    dot = v1.Px() * v2.Px() + v1.Py() * v2.Py() + v1.Pz() * v2.Pz()
    mag1 = math.sqrt(v1.Px()**2 + v1.Py()**2 + v1.Pz()**2)
    mag2 = math.sqrt(v2.Px()**2 + v2.Py()**2 + v2.Pz()**2)
    
    if mag1 == 0 or mag2 == 0:
        return 0.0
    
    cos_theta = dot / (mag1 * mag2)
    cos_theta = max(-1.0, min(1.0, cos_theta))
    return math.acos(cos_theta)


def lhetoroot_test():
    # Open LHE file
    try:
        myfile = open(filename, 'r')
    except IOError:
        print("Error: Could not open LHE file: {}".format(filename))
        return 1
    
    # Create ROOT file and tree
    outfile = ROOT.TFile(outputName, "RECREATE")
    tree = ROOT.TTree("events", "Z and H analysis tree")
    
    # Variables for Z particle - use array('d') for double precision
    z_px = array('d', [0.0])
    z_py = array('d', [0.0])
    z_pz = array('d', [0.0])
    z_e  = array('d', [0.0])
    
    # Variables for H particle
    h_px = array('d', [0.0])
    h_py = array('d', [0.0])
    h_pz = array('d', [0.0])
    h_e  = array('d', [0.0])
    
    # Analysis variables
    h_pt = array('d', [0.0])
    h_eta = array('d', [0.0])
    h_phi = array('d', [0.0])
    h_mass = array('d', [0.0])
    z_pt = array('d', [0.0])
    z_eta = array('d', [0.0])
    z_phi = array('d', [0.0])
    z_mass = array('d', [0.0])
    angle_zh = array('d', [0.0])
    
    # Branches - using the array objects directly
    tree.Branch("z_px", z_px, "z_px/D")
    tree.Branch("z_py", z_py, "z_py/D")
    tree.Branch("z_pz", z_pz, "z_pz/D")
    tree.Branch("z_e", z_e, "z_e/D")
    tree.Branch("z_pt", z_pt, "z_pt/D")
    tree.Branch("z_eta", z_eta, "z_eta/D")
    tree.Branch("z_phi", z_phi, "z_phi/D")
    tree.Branch("z_mass", z_mass, "z_mass/D")
    
    tree.Branch("h_px", h_px, "h_px/D")
    tree.Branch("h_py", h_py, "h_py/D")
    tree.Branch("h_pz", h_pz, "h_pz/D")
    tree.Branch("h_e", h_e, "h_e/D")
    tree.Branch("h_pt", h_pt, "h_pt/D")
    tree.Branch("h_eta", h_eta, "h_eta/D")
    tree.Branch("h_phi", h_phi, "h_phi/D")
    tree.Branch("h_mass", h_mass, "h_mass/D")
    
    tree.Branch("angle_zh", angle_zh, "angle_zh/D")
    
    in_event = False
    event_count = 0
    z_count = 0
    h_count = 0
    entries_found = 0
    
    z_momentum = ROOT.TLorentzVector()
    h_momentum = ROOT.TLorentzVector()
    
    for line in myfile:
        # Check for event start
        if "<event>" in line:
            in_event = True
            z_momentum.SetPxPyPzE(0, 0, 0, 0)
            h_momentum.SetPxPyPzE(0, 0, 0, 0)
            z_count = 0
            h_count = 0
            continue
        
        # Check for event end
        if "</event>" in line:
            in_event = False
            event_count += 1
            
            # Calculate angle if both particles found
            if z_count > 0 and h_count > 0:
                angle_zh_value = calculate_angle(z_momentum, h_momentum)
                
                # Fill tree - assign to first element of array
                z_px[0] = z_momentum.Px()
                z_py[0] = z_momentum.Py()
                z_pz[0] = z_momentum.Pz()
                z_e[0] = z_momentum.E()
                z_pt[0] = z_momentum.Pt()
                z_eta[0] = z_momentum.Eta()
                z_phi[0] = z_momentum.Phi()
                z_mass[0] = z_momentum.M()
                
                h_px[0] = h_momentum.Px()
                h_py[0] = h_momentum.Py()
                h_pz[0] = h_momentum.Pz()
                h_e[0] = h_momentum.E()
                h_pt[0] = h_momentum.Pt()
                h_eta[0] = h_momentum.Eta()
                h_phi[0] = h_momentum.Phi()
                h_mass[0] = h_momentum.M()
                
                angle_zh[0] = angle_zh_value
                
                tree.Fill()
                entries_found += 1
            
            # Check if we've reached the maximum number of events
            if event_count >= MAX_EVENTS:
                break
            continue
        
        # Process particles in event
        if in_event:
            if not line.strip() or line[0] == '#':
                continue
            
            parts = line.strip().split()
            if len(parts) != 13:
                continue
            
            values = [float(x) for x in parts]
            
            pdgid = int(values[0])
            status = int(values[1])
            
            # Only consider intermediate particles (status = 2)
            if status != 2:
                continue
            
            # Get Z particle
            if pdgid == Z_PDGID:
                z_momentum.SetPx(values[6])
                z_momentum.SetPy(values[7])
                z_momentum.SetPz(values[8])
                z_momentum.SetE(values[9])
                z_count += 1
            
            # Get H particle
            if pdgid == H_PDGID:
                h_momentum.SetPx(values[6])
                h_momentum.SetPy(values[7])
                h_momentum.SetPz(values[8])
                h_momentum.SetE(values[9])
                h_count += 1
    
    myfile.close()
    
    # Save and close
    outfile.Write()
    outfile.Close()
    
    print("Conversion complete! (test mode: max {} events)".format(MAX_EVENTS))
    print("Processed {} events".format(event_count))
    print("Found {} events with both Z and H".format(entries_found))
    
    return 0


if __name__ == "__main__":
    sys.exit(lhetoroot_test())