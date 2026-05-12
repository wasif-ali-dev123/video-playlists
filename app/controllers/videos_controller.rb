# frozen_string_literal: true

class VideosController < ApplicationController
  ITEMS_PER_PAGE = 20

  before_action :set_videos_data

  def index
    if params[:search].present?
      @videos      = search_title(params[:search])
      @total_pages = 1
    else
      @videos, @total_pages = fetch_videos_and_page
    end
  end

  private

  def fetch_videos_and_page
    videos      = @videos_data['videos']
    total_items = @videos_data['meta']['total']
    total_pages = (total_items.to_f / ITEMS_PER_PAGE).ceil

    [videos, total_pages]
  end

  def search_title(title)
    downcased = title.downcase
    api_matches = @videos_data['videos'].select { |v| v['title'].downcase.include?(downcased) }
    db_matches  = Video.all.select { |v| v.title.downcase.include?(downcased) }

    api_matches.concat(db_matches).uniq { |entry| entry['video_id'] }
  end

  def set_videos_data
    @page = params[:page].to_i.positive? ? params[:page].to_i : 1
    @videos_data = VideosDataService.call(@page)
  end
end
