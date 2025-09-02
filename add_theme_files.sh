#!/bin/bash

echo "🎨 Adding Theme files to Xcode project..."

# Navigate to project directory
cd "/Users/daniellindorfer/Builds/padel-counter"

# Check if files exist
if [ ! -f "PadelCounter/Theme/AppTheme.swift" ]; then
    echo "❌ Theme files not found. Make sure they were created correctly."
    exit 1
fi

echo "✅ Theme files found"
echo "📁 Files to add:"
echo "   - AppTheme.swift"
echo "   - ThemeConfiguration.swift"
echo "   - ThemeDemo.swift"

echo ""
echo "🔧 To add these files to Xcode:"
echo "1. Open PadelCounter.xcodeproj in Xcode"
echo "2. Right-click on 'PadelCounter' in the navigator"
echo "3. Select 'New Group' and name it 'Theme'"
echo "4. Right-click on the new 'Theme' group"
echo "5. Select 'Add Files to PadelCounter'"
echo "6. Navigate to: $(pwd)/PadelCounter/Theme/"
echo "7. Select all .swift files and click 'Add'"

echo ""
echo "Or drag and drop the files directly from Finder into Xcode!"
echo ""
echo "📂 Theme folder location: $(pwd)/PadelCounter/Theme/"
echo ""
echo "🚀 After adding, your app will have:"
echo "   - Easy CTA color changes"
echo "   - Dark mode support"
echo "   - Professional theming system"

# Open the project in Xcode
if command -v open &> /dev/null; then
    echo "🔄 Opening Xcode project..."
    open PadelCounter.xcodeproj
fi

# Open Finder to the Theme folder
echo "📁 Opening Theme folder in Finder..."
open PadelCounter/Theme/

echo "✨ Ready to add theme files to Xcode!"