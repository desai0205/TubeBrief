# Sample data for development

puts "Seeding TubeBrief..."

VideoSummary.find_or_create_by!(video_id: "dQw4w9WgXcQ") do |summary|
  summary.youtube_url = "https://www.youtube.com/watch?v=dQw4w9WgXcQ"
  summary.title = "Sample Video (Pending)"
  summary.status = "pending"
end

VideoSummary.find_or_create_by!(video_id: "jNQXAC9IVRw") do |summary|
  summary.youtube_url = "https://www.youtube.com/watch?v=jNQXAC9IVRw"
  summary.title = "Me at the zoo"
  summary.status = "completed"
  summary.short_summary = "This is a sample completed summary used for UI development. Replace it by generating a real summary from the home page."
  summary.key_takeaways = [
    "Sample takeaway one",
    "Sample takeaway two",
    "Sample takeaway three"
  ].to_json
  summary.important_topics = [
    "Sample topic A",
    "Sample topic B"
  ].to_json
  summary.action_items = [
    "Try pasting a real YouTube URL on the home page"
  ].to_json
end

puts "Done! Created #{VideoSummary.count} video summaries."
