# frozen_string_literal: true

require 'test_helper'

class PlaylistsControllerTest < ActionDispatch::IntegrationTest
  test 'GET show renders playlist with its videos' do
    playlist = playlists(:favourites)
    get playlist_path(playlist)
    assert_response :success
    assert_select 'h1', playlist.name
  end

  test 'GET show for non-existent playlist redirects to root' do
    get playlist_path(id: 999_999)
    assert_redirected_to root_path
  end

  test 'GET new renders the new playlist form' do
    get new_playlist_path
    assert_response :success
    assert_select 'form'
  end

  test 'POST create with valid name creates playlist and redirects to videos' do
    assert_difference('Playlist.count', 1) do
      post playlists_path, params: { playlist: { name: 'New Playlist' } }
    end
    assert_redirected_to videos_path
    follow_redirect!
    assert_match 'Playlist created successfully', flash[:notice]
  end

  test 'POST create with blank name does not create playlist and re-renders form' do
    assert_no_difference('Playlist.count') do
      post playlists_path, params: { playlist: { name: '' } }
    end
    assert_response :unprocessable_entity
  end
end
