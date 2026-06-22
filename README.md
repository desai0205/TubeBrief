# TubeBrief

TubeBrief is a Ruby on Rails 8 application that turns YouTube videos into AI-generated summaries. Paste a URL, fetch the transcript, and get a structured brief with key takeaways, important topics, and action items.

## Tech Stack

- **Ruby on Rails 8** with Hotwire (Turbo + Stimulus)
- **PostgreSQL**
- **Tailwind CSS**
- **Solid Queue** for background jobs
- **Groq API** via the `ruby-openai` gem's OpenAI-compatible API
- **dotenv-rails** for environment variables

## Features

- Home page with YouTube URL input and recent summaries
- Background summary generation with live processing states
- Summary detail page with short summary, takeaways, topics, and action items
- Full history page
- Graceful error handling for invalid URLs, missing transcripts, and AI/network failures

## Prerequisites

- Ruby 3.3+
- PostgreSQL
- [Groq API key](https://console.groq.com)

## Setup

1. **Clone and install dependencies**

```bash
cd TubeBrief
bundle install
```

2. **Configure environment variables**

```bash
cp .env.example .env
```

Edit `.env` if needed:

```env
GROQ_API_KEY=your_groq_api_key_here
GROQ_BASE_URL=https://api.groq.com/openai
GROQ_MODEL=llama-3.3-70b-versatile
```

3. **Create and migrate the database**

```bash
bin/rails db:create db:migrate
bin/rails runner "load Rails.root.join('db/queue_schema.rb') unless ActiveRecord::Base.connection.table_exists?('solid_queue_jobs')"
```

Or run the full setup script:

```bash
bin/setup --skip-server
```

4. **(Optional) Load sample data**

```bash
bin/rails db:seed
```

5. **Start the app**

```bash
bin/dev
```

This starts the Rails server, Tailwind CSS watcher, and Solid Queue worker.

Visit [http://localhost:3000](http://localhost:3000)

## Usage

1. Open the home page
2. Paste a YouTube URL (supports `youtube.com`, `youtu.be`, shorts, and embed links)
3. Click **Summarize**
4. Wait on the summary page while the job runs
5. View the completed brief or browse past summaries on the History page

## Architecture

### Models

- `VideoSummary` — stores URL, transcript, AI output, and status

### Service Objects

| Service | Responsibility |
|---------|----------------|
| `YoutubeUrlParserService` | Validates and extracts the 11-character video ID |
| `YoutubeTranscriptService` | Fetches captions and video title from YouTube |
| `OpenaiSummaryService` | Sends transcript to Groq and parses structured JSON |

### Background Jobs

- `GenerateVideoSummaryJob` — orchestrates transcript fetch, AI summarization, and Turbo Stream updates

### Routes

| Method | Path | Action |
|--------|------|--------|
| GET | `/` | Home page |
| GET | `/video_summaries` | History |
| POST | `/video_summaries` | Create summary |
| GET | `/video_summaries/:id` | Show summary |

## Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `GROQ_API_KEY` | — | Groq API key (required) |
| `GROQ_BASE_URL` | `https://api.groq.com/openai` | Groq API base URL |
| `GROQ_MODEL` | `llama-3.3-70b-versatile` | Model name passed to the API |

## Error Handling

| Scenario | User-facing message |
|----------|---------------------|
| Invalid URL | "That doesn't look like a valid YouTube URL." |
| No transcript | "No captions are available for this video." |
| Network failure | Connection error with retry guidance |
| AI failure | "AI summarization failed" or generic fallback |

> **Note:** YouTube may block transcript requests from datacenter/cloud IPs. Run the app on a residential network or local machine for best results.

## Running Tests

```bash
bin/rails test
```

## Production Notes

- Solid Queue is configured for production via `config.active_job.queue_adapter = :solid_queue`
- Run `bin/jobs` as a separate process or enable `SOLID_QUEUE_IN_PUMA=1`
- Set `GROQ_API_KEY` in your production environment

## License

MIT
