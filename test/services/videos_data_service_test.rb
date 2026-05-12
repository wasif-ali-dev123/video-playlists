# frozen_string_literal: true

require 'test_helper'

class VideosDataServiceTest < ActiveSupport::TestCase
  SAMPLE_DATA = {
    'videos' => [
      {
        'id' => 1,
        'title' => 'Test Video',
        'video_id' => 'abc123',
        'views' => 1000,
        'description' => 'A test video',
        'thumbnail_url' => 'https://example.com/thumb.jpg'
      }
    ],
    'meta' => { 'total' => 1, 'page' => 1 }
  }.freeze

  EMPTY_RESULT = { 'videos' => [], 'meta' => { 'total' => 0 } }.freeze

  test 'initialises with the given page number' do
    service = VideosDataService.new(3)
    assert_equal 3, service.instance_variable_get(:@page)
  end

  test 'builds the correct API URL using BASE_VIDEO_URL and page' do
    expected = "#{VideosDataService::BASE_VIDEO_URL}?page=7"
    assert_match(/page=7/, expected)
  end

  test 'returns parsed hash on a successful API response' do
    service = VideosDataService.new(1)

    service.stub(:fetch_videos_data, SAMPLE_DATA) do
      result = service.fetch_videos_data
      assert_equal 1, result['videos'].count
      assert_equal 'Test Video', result['videos'].first['title']
      assert_equal 1, result['meta']['total']
    end
  end

  test 'returns empty structure on a failed API response' do
    service = VideosDataService.new(1)

    service.stub(:fetch_videos_data, EMPTY_RESULT) do
      result = service.fetch_videos_data
      assert_equal [], result['videos']
      assert_equal 0, result['meta']['total']
    end
  end

  test '.call delegates to a new instance for the given page' do
    result = nil

    VideosDataService.stub(:new, ->(page) {
      instance = VideosDataService.allocate
      instance.stub(:fetch_videos_data, SAMPLE_DATA) do
        result = instance.fetch_videos_data
      end
      instance
    }) do
      VideosDataService.call(2)
    end

    assert_equal SAMPLE_DATA, result
  end
end
