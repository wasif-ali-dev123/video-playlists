# frozen_string_literal: true

require 'test_helper'

module Playlists
  class VideosControllerTest < ActionDispatch::IntegrationTest
    test 'POST create adds a video to the playlist' do
      playlist = playlists(:favourites)
      assert_difference('Video.count', 1) do
        post playlist_videos_path(playlist),
             params: {
               video: {
                 video_id: 'newvid99',
                 title: 'New Video',
                 description: 'A new video',
                 thumbnail_url: 'https://example.com/new.jpg',
                 views: 10
               }
             }
      end
      assert_redirected_to playlist_path(playlist)
      follow_redirect!
      assert_match 'Video added to playlist successfully', flash[:notice]
    end

    test 'POST create with duplicate video_id redirects with error' do
      playlist = playlists(:favourites)
      assert_no_difference('Video.count') do
        post playlist_videos_path(playlist),
             params: {
               video: {
                 video_id: 'abc123',
                 title: 'Cats Again',
                 description: '',
                 thumbnail_url: '',
                 views: 0
               }
             }
      end
      assert_redirected_to playlist_path(playlist)
      follow_redirect!
      assert_match 'already exists in playlist', flash[:alert]
    end

    test 'DELETE destroy removes a video from the playlist' do
      playlist = playlists(:favourites)
      video = videos(:cats_video)
      assert_difference('Video.count', -1) do
        delete playlist_video_path(playlist, video)
      end
      assert_redirected_to playlist_path(playlist)
      follow_redirect!
      assert_match 'Video removed from playlist successfully', flash[:notice]
    end

    test 'DELETE destroy for non-existent video redirects to root' do
      playlist = playlists(:favourites)
      delete playlist_video_path(playlist, id: 999_999)
      assert_redirected_to root_path
    end
  end
end
