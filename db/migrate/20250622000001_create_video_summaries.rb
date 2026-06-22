class CreateVideoSummaries < ActiveRecord::Migration[8.1]
  def change
    create_table :video_summaries do |t|
      t.string :youtube_url, null: false
      t.string :video_id, null: false
      t.string :title
      t.text :transcript
      t.text :short_summary
      t.text :key_takeaways
      t.text :important_topics
      t.text :action_items
      t.string :status, null: false, default: "pending"
      t.text :error_message

      t.timestamps
    end

    add_index :video_summaries, :video_id
    add_index :video_summaries, :status
    add_index :video_summaries, :created_at
  end
end
