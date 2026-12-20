#!/bin/bash

# API Test Script for hindi-dub-api
# This script tests the complete flow of fetching a video stream

API_URL="http://localhost:4000"

echo "========================================="
echo "API Stream Fetch Test"
echo "========================================="
echo ""

# Step 1: Check if server is running
echo "Step 1: Checking server status..."
HEALTH=$(curl -s "$API_URL/")
if [ "$HEALTH" = "its ok" ]; then
    echo "✅ Server is running"
else
    echo "❌ Server is not responding"
    exit 1
fi
echo ""

# Step 2: Test with a movie ID (replace with a valid ID from allmovieland.art)
MOVIE_ID="${1:-11344}"
echo "Step 2: Testing mediaInfo endpoint with ID: $MOVIE_ID"
echo "Note: Replace $MOVIE_ID with a valid movie ID from allmovieland.art"
echo ""

MEDIA_INFO=$(curl -s "$API_URL/api/v1/mediaInfo?id=$MOVIE_ID")
echo "Response:"
echo "$MEDIA_INFO" | head -c 500
echo ""
echo ""

# Check if we got valid data
if echo "$MEDIA_INFO" | grep -q '"success":true'; then
    echo "✅ Successfully fetched media info"
    echo ""
    
    # Extract file and key from response (this is a simplified example)
    # In real usage, you'd parse the JSON properly
    echo "Step 3: Testing getStream endpoint"
    echo "You would use the 'file' and 'key' from the mediaInfo response"
    echo ""
    echo "Example:"
    echo "curl -X POST $API_URL/api/v1/getStream \\"
    echo "  -H 'Content-Type: application/json' \\"
    echo "  -d '{\"file\":\"<file_from_response>\",\"key\":\"<key_from_response>\"}'"
else
    echo "⚠️  Could not fetch media info"
    echo ""
    echo "Possible reasons:"
    echo "1. The movie ID '$MOVIE_ID' is not valid"
    echo "2. The external site (allmovieland.art) is rate limiting"
    echo "3. The player domain is offline"
    echo ""
    echo "To test with a valid movie:"
    echo "1. Visit https://allmovieland.art"
    echo "2. Find a movie and get its ID from the URL"
    echo "3. Run: ./test_stream.sh <movie_id>"
fi

echo ""
echo "========================================="
echo "Test Complete"
echo "========================================="