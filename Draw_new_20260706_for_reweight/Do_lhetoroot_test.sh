#!/bin/bash

# Script to process ZH_Hto2B_Zto2L_SMEFTsim_topU3l* directories

# Find all directories matching the pattern
for dir in ZH_Hto2B_Zto2L_SMEFTsim_topU3l*/; do
    # Remove trailing slash
    dir=${dir%/}
    
    echo "========================================="
    echo "Processing directory: $dir"
    
    # Check if directory exists
    if [ ! -d "$dir" ]; then
        echo "Directory $dir does not exist, skipping..."
        continue
    fi
    
    # Check if ZH_analysis.root exists
    root_file="$dir/ZH_analysis.root"
    
    if [ -f "$root_file" ]; then
        echo "Found $root_file"
        
        # Count events in ROOT file using ROOT
        event_count=$(root -l -b -q -e "TFile f(\"$root_file\"); TTree* t = (TTree*)f.Get(\"events\"); if(t) std::cout << t->GetEntries() << std::endl; else std::cout << 0 << std::endl; f.Close();" 2>/dev/null | tail -1 | grep -E '^[0-9]+$' || echo "0")
        
        # Alternative method using python if ROOT command fails
        if [ -z "$event_count" ] || [ "$event_count" = "0" ]; then
            echo "ROOT command failed, trying python method..."
            event_count=$(python3 -c "
import ROOT
try:
    f = ROOT.TFile('$root_file')
    t = f.Get('events')
    if t:
        print(t.GetEntries())
    else:
        print(0)
    f.Close()
except:
    print(0)
" 2>/dev/null)
        fi
        
        # Check if we got a valid number
        if ! [[ "$event_count" =~ ^[0-9]+$ ]]; then
            echo "Warning: Could not determine event count, will process anyway"
            event_count=0
        fi
        
        echo "Events in ROOT file: $event_count"
        
        # Check if events > 250,000
        if [ "$event_count" -ge 250000 ]; then
            echo "✅ Already has $event_count events (>= 250,000), skipping..."
            continue
        else
            echo "⏳ Only $event_count events (or file is empty), will reprocess..."
        fi
    else
        echo "⚠️  $root_file does not exist, will create..."
        event_count=0
    fi
    
    # Change to directory and run python script
    echo "Running: cd $dir && python3 ../lhetoroot_test.py"
    cd "$dir"
    
    # Execute python script
    python3 ../lhetoroot_test.py
    
    # Check exit status
    if [ $? -eq 0 ]; then
        echo "✅ Successfully processed $dir"
    else
        echo "❌ Failed to process $dir"
    fi
    
    # Return to original directory
    cd - > /dev/null
    
    echo "========================================="
    echo ""
done

echo "All done!"