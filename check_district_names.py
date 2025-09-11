#!/usr/bin/env python3

def load_official_districts():
    """Load official district names from all_states_districts.txt"""
    official_districts = set()
    
    with open('/Users/pratiksharao/Desktop/Tech4Dev/dbt_dani_sports/models/prod/all_states_districts.txt', 'r') as f:
        for line in f:
            line = line.strip()
            # Skip headers, separators, and empty lines
            if (line and 
                not line.startswith('=') and 
                not line.startswith('-') and 
                not line.endswith('districts)') and
                not 'District Names' in line and
                '. ' in line):
                # Extract district name after the number
                district_name = line.split('. ', 1)[1]
                official_districts.add(district_name.lower())
    
    return official_districts

def check_districts():
    """Check staging and kobo districts against official list"""
    
    # Your data from the queries
    staging_districts = {
        'chhatarpur', 'ranchi', 'chandauli', 'muzaffarpur', 'gaya', 'aurangabad', 
        'vidisha', 'sidhharthnagar', 'begusarai', 'chitrakoot', 'palamu', 'guna', 
        'khunti', 'nawada', 'uttar pradesh', 'fatehpur', 'khandwa', 'dumka', 
        'singrauli', 'giridih', 'hazaribagh', 'sonbhadra', 'west singhbhum', 'simdega'
    }
    
    kobo_districts = {
        'simdega', 'chhatarpur', 'west_singbhum', 'ranchi', 'chandauli', 
        'muzaffarpur', 'gaya', 'aurangabad', 'vidisha', 'sidhharthnagar', 
        'begusarai', 'palamu', 'chitrakoot', 'nawada', 'guna', 'khunti', 
        'khandwa', 'fatehpur', 'dumka', 'giridih', 'singrauli', 'hazaribagh', 'sonbhadra'
    }
    
    # Load official districts
    official_districts = load_official_districts()
    
    print("🏛️  DISTRICT NAME VALIDATION")
    print("=" * 50)
    print(f"Official districts loaded: {len(official_districts)}")
    print()
    
    # Check staging districts
    print("📋 STAGING DISTRICTS CHECK:")
    staging_issues = []
    for district in sorted(staging_districts):
        if district == 'uttar pradesh':
            print(f"   ⚠️  {district:<20} - KNOWN ISSUE (state name, not district)")
        elif district.lower() in official_districts:
            print(f"   ✅ {district:<20} - MATCH")
        else:
            print(f"   ❌ {district:<20} - NO MATCH")
            staging_issues.append(district)
    
    print()
    print("📱 KOBO DISTRICTS CHECK:")
    kobo_issues = []
    for district in sorted(kobo_districts):
        # Handle underscore variation
        district_clean = district.replace('_', ' ')
        
        if district_clean.lower() in official_districts:
            if '_' in district:
                print(f"   ⚠️  {district:<20} - MATCH (but has underscore: '{district_clean}')")
            else:
                print(f"   ✅ {district:<20} - MATCH")
        else:
            print(f"   ❌ {district:<20} - NO MATCH")
            kobo_issues.append(district)
    
    print()
    print("🔍 SPELLING SUGGESTIONS:")
    
    # Find potential matches for issues
    all_issues = staging_issues + kobo_issues
    for issue_district in all_issues:
        issue_clean = issue_district.replace('_', ' ').lower()
        print(f"\n❌ '{issue_district}' - Looking for similar districts:")
        
        # Simple similarity check
        for official in sorted(official_districts):
            if (issue_clean in official or 
                official in issue_clean or
                any(word in official for word in issue_clean.split() if len(word) > 3)):
                print(f"   🤔 Maybe: {official}")
    
    print()
    print("📊 SUMMARY:")
    print(f"Staging issues: {len(staging_issues)} (excluding 'uttar pradesh')")
    print(f"Kobo issues: {len(kobo_issues)}")
    
    if not staging_issues and not kobo_issues:
        print("🎉 All districts match the official list!")
    
    return staging_issues, kobo_issues

if __name__ == "__main__":
    check_districts()