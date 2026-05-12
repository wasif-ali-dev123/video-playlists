# frozen_string_literal: true

require 'test_helper'

class PlaylistTest < ActiveSupport::TestCase
  test 'valid when name is present' do
    playlist = Playlist.new(name: 'My Playlist')
    assert playlist.valid?
  end

  test 'invalid when name is blank' do
    playlist = Playlist.new(name: '')
    assert_not playlist.valid?
    assert_includes playlist.errors[:name], "can't be blank"
  end

  test 'invalid when name is nil' do
    playlist = Playlist.new(name: nil)
    assert_not playlist.valid?
  end

  test 'has many videos' do
    playlist = playlists(:favourites)
    assert_respond_to playlist, :videos
  end

  test 'destroying playlist destroys associated videos' do
    playlist = playlists(:favourites)
    assert_difference('Video.count', -playlist.videos.count) do
      playlist.destroy
    end
  end
end
