# Hindi Dub API - Movies & Series Streaming API

A RESTful API for fetching movies and TV series in Indian dubbed languages (Hindi, Tamil, Telugu, Bengali) from allmovieland.art.

## 🎯 Overview

This API scrapes and proxies content from allmovieland.art to provide:
- Movie information and metadata
- TV series season and episode lists
- Video stream URLs for playback
- Multi-language support (Hindi, Tamil, Telugu, Bengali dubs)

## 🚀 Quick Start

### Prerequisites

- Node.js 18+ and npm
- Access to allmovieland.art (or similar content source)

### Installation

```bash
# Clone the repository
git clone <your-repo-url>
cd hindi-dub-api

# Install dependencies
npm install

# Configure environment variables
cp .env.example .env
# Edit .env and set BASE_URL
```

### Environment Variables

Create a `.env` file with the following variables:

```env
# Base URL of the content source (required)
BASE_URL=https://allmovieland.art

# Server port (optional, defaults to 5001)
PORT=5001

# Enable rate limiting (optional, defaults to false)
RATE_LIMIT=true
```

### Running the Server

```bash
# Development mode (with hot reload)
npm run dev

# Production mode
npm run build
npm start
```

The API will be available at `http://localhost:5001` (or your configured PORT).

## 📡 API Endpoints

### Base URL
```
http://localhost:5001/api/v1
```

### 1. Health Check

```http
GET /
```

**Response:**
```
its ok
```

### 2. Get Media Information

Fetches movie/series metadata and available streams.

```http
GET /api/v1/mediaInfo?id={movie_id}
```

**Parameters:**
- `id` (required): Movie/series identifier from allmovieland.art

**Example:**
```bash
curl "http://localhost:5001/api/v1/mediaInfo?id=11344"
```

**Success Response:**
```json
{
  "success": true,
  "data": {
    "playlist": [
      {
        "title": "Hindi",
        "file": "/stream/hindi.m3u8",
        "folder": [...]
      },
      {
        "title": "Tamil",
        "file": "/stream/tamil.m3u8",
        "folder": [...]
      }
    ],
    "key": "csrf-token-here"
  }
}
```

**Error Response:**
```json
{
  "success": false,
  "message": "Media not found"
}
```

### 3. Get Season List (for TV Series)

Fetches all seasons and episodes for a TV series.

```http
GET /api/v1/getSeasonList?id={series_id}
```

**Parameters:**
- `id` (required): Series identifier from allmovieland.art

**Example:**
```bash
curl "http://localhost:5001/api/v1/getSeasonList?id=11344"
```

**Success Response (TV Series):**
```json
{
  "success": true,
  "data": {
    "seasons": [
      {
        "season": "Season 1",
        "totalEpisodes": 10,
        "lang": ["Hindi", "Tamil", "Telugu"]
      },
      {
        "season": "Season 2",
        "totalEpisodes": 8,
        "lang": ["Hindi", "Tamil"]
      }
    ],
    "type": "tv"
  }
}
```

**Success Response (Movie):**
```json
{
  "success": true,
  "data": {
    "seasons": [
      {
        "lang": ["Hindi", "Tamil", "Telugu", "Bengali"]
      }
    ],
    "type": "movie"
  }
}
```

### 4. Get Stream URL

Fetches the actual video stream URL for playback.

```http
POST /api/v1/getStream
Content-Type: application/json
```

**Request Body:**
```json
{
  "file": "/stream/hindi.m3u8",
  "key": "csrf-token-from-mediaInfo"
}
```

**Example:**
```bash
curl -X POST "http://localhost:5001/api/v1/getStream" \
  -H "Content-Type: application/json" \
  -d '{"file":"/stream/hindi.m3u8","key":"your-csrf-token"}'
```

**Success Response:**
```json
{
  "success": true,
  "data": {
    "link": "#EXTM3U\n#EXT-X-VERSION:3\n#EXT-X-TARGETDURATION:10\n..."
  }
}
```

The `link` field contains an HLS (HTTP Live Streaming) playlist that can be used with video players.

## 🎨 Building a Frontend App

### Tech Stack Recommendations

- **Framework**: React, Vue, or Next.js
- **Video Player**: Video.js, Plyr, or HLS.js
- **Styling**: Tailwind CSS, Chakra UI, or Material-UI
- **State Management**: Redux, Zustand, or React Query

### Example: React App with Video Player

```jsx
import React, { useState, useEffect } from 'react';
import VideoPlayer from './VideoPlayer';

const API_BASE = 'http://localhost:5001/api/v1';

function MovieApp() {
  const [movies, setMovies] = useState([]);
  const [selectedMovie, setSelectedMovie] = useState(null);
  const [streamUrl, setStreamUrl] = useState(null);
  const [loading, setLoading] = useState(false);

  // Fetch movie info
  const fetchMovieInfo = async (id) => {
    setLoading(true);
    try {
      const response = await fetch(`${API_BASE}/mediaInfo?id=${id}`);
      const data = await response.json();
      
      if (data.success) {
        setSelectedMovie(data.data);
        
        // Get stream URL for first language
        const streamResponse = await fetch(`${API_BASE}/getStream`, {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({
            file: data.data.playlist[0].file,
            key: data.data.key
          })
        });
        
        const streamData = await streamResponse.json();
        if (streamData.success) {
          setStreamUrl(streamData.data.link);
        }
      }
    } catch (error) {
      console.error('Error fetching movie:', error);
    }
    setLoading(false);
  };

  return (
    <div className="movie-app">
      <h1>Movie Streaming App</h1>
      
      {selectedMovie && (
        <VideoPlayer 
          src={streamUrl} 
          type="application/x-mpegURL"
        />
      )}
      
      {/* Add your movie list and UI here */}
    </div>
  );
}

export default MovieApp;
```

### Video Player Component

```jsx
import React from 'react';
import Video from 'react-video-player';
import 'react-video-player/dist/index.css';

function VideoPlayer({ src, type }) {
  if (!src) return <div>Loading...</div>;
  
  return (
    <div className="video-container">
      <Video
        src={src}
        type={type}
        controls={true}
        autoplay={false}
      />
    </div>
  );
}

export default VideoPlayer;
```

## 🚀 Deployment

### Deploy to Vercel

1. **Install Vercel CLI:**
```bash
npm i -g vercel
```

2. **Deploy:**
```bash
vercel
```

3. **Set Environment Variables:**
```bash
vercel env add BASE_URL
# Enter: https://allmovieland.art
```

### Deploy to Railway

1. **Install Railway CLI:**
```bash
npm i -g @railway/cli
```

2. **Deploy:**
```bash
railway login
railway init
railway up
```

3. **Set Environment Variables:**
```bash
railway variables set BASE_URL=https://allmovieland.art
```

### Deploy to Heroku

1. **Create Procfile:**
```
web: npm start
```

2. **Deploy:**
```bash
heroku create your-app-name
heroku config:set BASE_URL=https://allmovieland.art
git push heroku main
```

### Deploy to Docker

**Dockerfile:**
```dockerfile
FROM node:18-alpine

WORKDIR /app

COPY package*.json ./
RUN npm ci --only=production

COPY . .
RUN npm run build

EXPOSE 5001

CMD ["node", "dist/index.js"]
```

**Build and run:**
```bash
docker build -t hindi-dub-api .
docker run -p 5001:5001 -e BASE_URL=https://allmovieland.art hindi-dub-api
```

## 🔧 Configuration

### Rate Limiting

Enable rate limiting in `.env`:
```env
RATE_LIMIT=true
```

This limits requests to 10 per 5 minutes per IP address.

### CORS

CORS is enabled for all origins by default. To restrict:

```typescript
// index.ts
app.use(
  cors({
    origin: ["https://yourdomain.com", "https://www.yourdomain.com"],
    credentials: true,
  })
);
```

## 📚 Finding Movie IDs

To get movie/series IDs:

1. Visit [allmovieland.art](https://allmovieland.art)
2. Browse or search for content
3. Click on a movie/series
4. Extract the ID from the URL:
   - URL: `https://allmovieland.art/11344-killr.html`
   - ID: `11344`

## 🐛 Troubleshooting

### "Something went wrong" Error

**Possible causes:**
1. Invalid movie ID
2. Content not available
3. Rate limiting from source site
4. Network connectivity issues

**Solution:**
- Verify the movie ID is correct
- Try a different movie ID
- Wait and retry (rate limiting)
- Check if BASE_URL is accessible

### "Media not found" Error

**Possible causes:**
1. Movie ID doesn't exist
2. Content was removed from source
3. Geographic restrictions

**Solution:**
- Verify the movie exists on allmovieland.art
- Try a different movie
- Check if the content is available in your region

### Stream Not Playing

**Possible causes:**
1. CORS issues
2. Invalid stream URL
3. Video player doesn't support HLS

**Solution:**
- Use HLS.js or Video.js for HLS support
- Check browser console for errors
- Verify the stream URL is valid
- Ensure CORS is properly configured

## 📖 API Usage Examples

### JavaScript/TypeScript

```typescript
const API_BASE = 'http://localhost:5001/api/v1';

// Get movie info
async function getMovieInfo(id: string) {
  const response = await fetch(`${API_BASE}/mediaInfo?id=${id}`);
  return response.json();
}

// Get season list
async function getSeasonList(id: string) {
  const response = await fetch(`${API_BASE}/getSeasonList?id=${id}`);
  return response.json();
}

// Get stream URL
async function getStream(file: string, key: string) {
  const response = await fetch(`${API_BASE}/getStream`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ file, key })
  });
  return response.json();
}

// Usage
const movieInfo = await getMovieInfo('11344');
if (movieInfo.success) {
  const stream = await getStream(
    movieInfo.data.playlist[0].file,
    movieInfo.data.key
  );
  console.log('Stream URL:', stream.data.link);
}
```

### Python

```python
import requests

API_BASE = 'http://localhost:5001/api/v1'

def get_movie_info(movie_id):
    response = requests.get(f'{API_BASE}/mediaInfo', params={'id': movie_id})
    return response.json()

def get_stream(file, key):
    response = requests.post(
        f'{API_BASE}/getStream',
        json={'file': file, 'key': key}
    )
    return response.json()

# Usage
movie_info = get_movie_info('11344')
if movie_info['success']:
    stream = get_stream(
        movie_info['data']['playlist'][0]['file'],
        movie_info['data']['key']
    )
    print('Stream URL:', stream['data']['link'])
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

## 📄 License

ISC License

## ⚠️ Disclaimer

This API is for educational purposes only. Users are responsible for:
- Complying with all applicable laws
- Respecting content ownership and copyright
- Proper usage of the API
- Not overloading the source website

## 🔗 Resources

- [HLS.js - HLS Video Player](https://github.com/video-dev/hls.js)
- [Video.js - Video Player](https://videojs.com/)
- [React Video Player](https://github.com/vidstack/react)
- [allmovieland.art](https://allmovieland.art) - Content Source

## 📞 Support

For issues and questions:
1. Check the troubleshooting section
2. Review the API documentation
3. Open an issue on GitHub

---

**Built with ❤️ for the streaming community**