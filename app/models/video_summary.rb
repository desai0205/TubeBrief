class VideoSummary < ApplicationRecord
  STATUSES = %w[pending processing completed failed].freeze

  validates :youtube_url, presence: true
  validates :video_id, presence: true, length: { is: 11 }
  validates :status, presence: true, inclusion: { in: STATUSES }

  scope :recent, -> { order(created_at: :desc) }
  scope :completed, -> { where(status: "completed") }

  def pending?
    status == "pending"
  end

  def processing?
    status == "processing"
  end

  def completed?
    status == "completed"
  end

  def failed?
    status == "failed"
  end

  def in_progress?
    pending? || processing?
  end

  def key_takeaways_list
    parse_list(key_takeaways)
  end

  def important_topics_list
    parse_list(important_topics)
  end

  def action_items_list
    parse_list(action_items)
  end

  def thumbnail_url
    "https://img.youtube.com/vi/#{video_id}/mqdefault.jpg"
  end

  def youtube_watch_url
    "https://www.youtube.com/watch?v=#{video_id}"
  end

  private

  def parse_list(value)
    return [] if value.blank?

    JSON.parse(value)
  rescue JSON::ParserError
    value.lines.map(&:strip).reject(&:blank?)
  end
end
