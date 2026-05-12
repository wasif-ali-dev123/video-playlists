# frozen_string_literal: true

require 'test_helper'

class VideoTest < ActiveSupport::TestCase
  test 'valid with all required attributes' do
    video = Video.new(
      playlist: playlists(:favourites),
      video_id: 'newvid1',
      title: 'Test Video',
      description: 'Test description',
      thumbnail_url: 'https://example.com/thumb.jpg',
      views: 42
    )
    assert video.valid?
  end

  test 'belongs to a playlist' do
    video = videos(:cats_video)
    assert_equal playlists(:favourites), video.playlist
  end

  test 'duplicate video_id in the same playlist is invalid' do
    duplicate = Video.new(
      playlist: playlists(:favourites),
      video_id: 'abc123',
      title: 'Duplicate',
      description: '',
      thumbnail_url: '',
      views: 0
    )
    assert_not duplicate.valid?
    assert_includes duplicate.errors[:video_id], 'already exists in playlist'
  end

  test 'same video_id in different playlists is valid' do
    video = Video.new(
      playlist: playlists(:favourites),
      video_id: 'xyz789',
      title: 'Rails Intro copy',
      description: '',
      thumbnail_url: '',
      views: 0
    )
    assert video.valid?
  end
end
