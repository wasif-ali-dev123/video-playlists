# frozen_string_literal: true

require 'test_helper'

class VideosControllerTest < ActionDispatch::IntegrationTest
  MOCK_API_DATA = {
    'videos' => [
      {
        'id' => 1,
        'title' => 'Funny Cats Compilation',
        'video_id' => 'abc123',
        'views' => 100_000,
        'description' => 'Cats doing funny things',
        'thumbnail_url' => 'https://example.com/cats.jpg'
      },
      {
        'id' => 2,
        'title' => 'Introduction to Rails',
        'video_id' => 'xyz789',
        'views' => 50_000,
        'description' => 'Learn Ruby on Rails',
        'thumbnail_url' => 'https://example.com/rails.jpg'
      },
      {
        'id' => 3,
        'title' => 'More Cats',
        'video_id' => 'cats99',
        'views' => 75_000,
        'description' => 'Even more cats',
        'thumbnail_url' => 'https://example.com/cats2.jpg'
      }
    ],
    'meta' => { 'total' => 3, 'page' => 1 }
  }.freeze

  EMPTY_API_DATA = { 'videos' => [], 'meta' => { 'total' => 0 } }.freeze

  test 'GET index renders successfully' do
    VideosDataService.stub(:call, MOCK_API_DATA) do
      get videos_path
      assert_response :success
    end
  end

  test 'GET index with search returns all matching videos' do
    VideosDataService.stub(:call, MOCK_API_DATA) do
      get videos_path, params: { search: 'cats' }
      assert_response :success
      assert_select 'h5.card-title', count: 2,
                    text: /Funny Cats Compilation|More Cats/
    end
  end

  test 'GET index with search is case-insensitive' do
    VideosDataService.stub(:call, MOCK_API_DATA) do
      get videos_path, params: { search: 'RAILS' }
      assert_response :success
      assert_select 'h5.card-title', count: 1, text: 'Introduction to Rails'
    end
  end

  test 'GET index with search that matches nothing returns empty results' do
    VideosDataService.stub(:call, MOCK_API_DATA) do
      get videos_path, params: { search: 'zzznomatch' }
      assert_response :success
      assert_select 'h5.card-title', count: 0
    end
  end

  test 'GET index when API is unavailable renders with empty videos' do
    VideosDataService.stub(:call, EMPTY_API_DATA) do
      get videos_path
      assert_response :success
    end
  end

  test 'GET index defaults to page 1 when page param is missing' do
    page_used = nil
    VideosDataService.stub(:call, ->(page) { page_used = page; MOCK_API_DATA }) do
      get videos_path
    end
    assert_equal 1, page_used
  end

  test 'GET index uses provided page param' do
    page_used = nil
    VideosDataService.stub(:call, ->(page) { page_used = page; MOCK_API_DATA }) do
      get videos_path, params: { page: 2 }
    end
    assert_equal 2, page_used
  end

  test 'GET index ignores non-positive page param and defaults to 1' do
    page_used = nil
    VideosDataService.stub(:call, ->(page) { page_used = page; MOCK_API_DATA }) do
      get videos_path, params: { page: 0 }
    end
    assert_equal 1, page_used
  end
end
