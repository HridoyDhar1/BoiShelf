#!/bin/bash

# Script to find all remaining Firebase references in the codebase
# Run this to get a complete list of files that still need Firebase->Supabase conversion

echo "=== Firebase References Still in Codebase ==="
echo ""
echo "Files with FirebaseAuth references:"
grep -r "FirebaseAuth" lib --include="*.dart" | grep -v "// removed" | head -20

echo ""
echo "Files with FirebaseFirestore references:"
grep -r "FirebaseFirestore" lib --include="*.dart" | grep -v "// removed" | head -20

echo ""
echo "Files with FirebaseStorage references:"
grep -r "FirebaseStorage" lib --include="*.dart" | grep -v "// removed" | head -20

echo ""
echo "Files with QueryDocumentSnapshot references:"
grep -r "QueryDocumentSnapshot" lib --include="*.dart" | head -20

echo ""
echo "Files with QuerySnapshot references:"
grep -r "QuerySnapshot" lib --include="*.dart" | grep -v "// removed" | head -20

echo ""
echo "Summary by file:"
echo "---"
find lib -name "*.dart" -exec grep -l "FirebaseAuth\|FirebaseFirestore\|FirebaseStorage" {} \; | sort

