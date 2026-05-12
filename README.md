# Video Playlist App

## Overview

A Ruby on Rails application that lets users browse videos fetched from the Mock YouTube API, organise them into named playlists, and manage playlist contents.

## Technologies

| Layer      | Technology                                      |
|------------|-------------------------------------------------|
| Backend    | Ruby 3.3.7, Rails 7.0.8                         |
| Frontend   | ERB, Bootstrap 5 (CDN), Stimulus, Turbo         |
| Database   | SQLite 3                                        |
| HTTP client| HTTParty                                        |
| API        | Mock YouTube API (see [API Reference](#api-reference)) |

## Data Schema

### `playlists`

| Column       | Type     | Constraints          |
|--------------|----------|----------------------|
| `id`         | integer  | primary key          |
| `name`       | string   | presence required    |
| `created_at` | datetime | not null             |
| `updated_at` | datetime | not null             |

### `videos`

| Column          | Type     | Constraints                                  |
|-----------------|----------|----------------------------------------------|
| `id`            | integer  | primary key                                  |
| `playlist_id`   | integer  | not null, foreign key → playlists            |
| `video_id`      | string   | unique per playlist (YouTube video ID)       |
| `title`         | string   |                                              |
| `description`   | text     |                                              |
| `thumbnail_url` | string   |                                              |
| `views`         | integer  |                                              |
| `created_at`    | datetime | not null                                     |
| `updated_at`    | datetime | not null                                     |

A `Video` record is a local copy of API data saved when a user adds a video to a playlist. Videos are scoped to a playlist — the same YouTube video can appear in different playlists but not twice in the same one.

## Public API / Routes

| Verb   | Path                             | Controller action                | Purpose                                 |
|--------|----------------------------------|----------------------------------|-----------------------------------------|
| GET    | `/`                              | `videos#index`                   | Home — paginated video list             |
| GET    | `/videos`                        | `videos#index`                   | Same as root; accepts `page` and `search` params |
| GET    | `/playlists/new`                 | `playlists#new`                  | New playlist form                       |
| POST   | `/playlists`                     | `playlists#create`               | Create a playlist                       |
| GET    | `/playlists/:id`                 | `playlists#show`                 | Show a playlist and its videos          |
| POST   | `/playlists/:playlist_id/videos` | `playlists/videos#create`        | Add a video to a playlist               |
| DELETE | `/playlists/:playlist_id/videos/:id` | `playlists/videos#destroy`   | Remove a video from a playlist          |

### `GET /videos` — query parameters

| Param    | Type    | Default | Description                          |
|----------|---------|---------|--------------------------------------|
| `page`   | integer | 1       | Page of API results to display (20 per page) |
| `search` | string  | —       | Filter videos by title (case-insensitive, searches both API page and saved videos) |

### `POST /playlists` — body

```
playlist[name]   string   required — name for the new playlist
```

Returns a redirect to `/videos` on success, or re-renders the form with errors on failure.

### `POST /playlists/:playlist_id/videos` — body

```
video[video_id]       string   YouTube video ID
video[title]          string
video[description]    string
video[thumbnail_url]  string
video[views]          integer
```

Returns a redirect to the playlist on success, or a redirect with an error flash on failure (e.g. duplicate video).

### `DELETE /playlists/:playlist_id/videos/:id`

Returns a redirect to the playlist on success or failure.

## Installation

### Prerequisites

- Ruby 3.3.7 (`rbenv install 3.3.7`)
- Bundler (`gem install bundler`)

### Setup

```bash
git clone <repo-url>
cd video-playlists

bundle install
bundle exec rails db:create db:migrate
bundle exec rails server
```

Open `http://localhost:3000`.

## Usage

### Browse videos

The home page (`/`) shows a paginated grid of videos fetched from the Mock YouTube API. Use the search bar in the header to filter by title. Pagination controls appear below the grid.

### Create a playlist

Click **Create Playlist** in the sidebar, enter a name, and submit.

### Add a video to a playlist

On the home page, open the **Add to Playlist** dropdown on a video card and choose a playlist. If no playlists exist yet, a prompt to create one is shown instead.

### Remove a video from a playlist

Navigate to a playlist via the sidebar, then click **Remove Video** on the video card.

## API Reference

### Mock YouTube API

**Base URL:** `https://mock-youtube-api-f3d0c17f0e38.herokuapp.com/api`

#### `GET /videos`

| Query param | Type    | Required | Description          |
|-------------|---------|----------|----------------------|
| `page`      | integer | no       | Page number (default 1) |

**Response:**

```json
{
  "videos": [
    {
      "id": 1,
      "title": "thanks for 5 million",
      "video_id": "H1tQhK0n5Qk",
      "views": 279357,
      "likes": 66689,
      "comments": 3144,
      "description": "#shorts",
      "thumbnail_url": "https://i.ytimg.com/vi/H1tQhK0n5Qk/default.jpg",
      "created_at": "2021-11-24T22:23:27.130Z",
      "updated_at": "2021-11-24T22:23:27.130Z"
    }
  ],
  "meta": {
    "total": 92,
    "page": 2
  }
}
```

`meta.total` is the total number of videos across all pages. The app calculates `total_pages = (meta.total / 20.0).ceil`.

On API error, `VideosDataService` returns `{ 'videos' => [], 'meta' => { 'total' => 0 } }` and logs the error.

## Known Issues

The following bugs are present in the current codebase and serve as the fix checklist:

1. **[CRITICAL] Search dedup logic is broken** — `VideosController#search_title` calls `.uniq { |entry| entry['id'] != entry['video_id'] }`. Because a video's numeric `id` is never equal to its string `video_id`, the block always returns `true`, so `uniq` treats every entry as a duplicate of the first and returns only one result.  
   _Fix: deduplicate on `video_id` value instead._

2. **[MEDIUM] Playlist create failure does not show validation errors** — `PlaylistsController#create` redirects to `videos_path` on save failure. The `new.html.erb` template already has an error-display block, but it is never reached because the controller redirects rather than re-rendering.  
   _Fix: render `new` on failure._

3. **[MINOR] No presence validation on `Playlist#name`** — A playlist can be created with a blank name.  
   _Fix: add `validates :name, presence: true` to the model._

4. **[MINOR] Flash `notice` maps to wrong Bootstrap class** — `ApplicationHelper#bootstrap_class_for` falls through to `alert-info` for `notice` type; it should return `alert-success`.  
   _Fix: add a `when 'notice'` branch returning `'alert-success'`._

5. **[ENV] Ruby version not pinned** — `.ruby-version` was empty; project now targets Ruby 3.3.7.

6. **[MISSING] No test suite** — Only Rails-generated boilerplate exists. Models, controllers, and the service object have no test coverage.
