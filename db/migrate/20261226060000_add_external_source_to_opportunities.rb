# 主催者の公式サイトへ案内する機会（外部の機会）を載せるための列
class AddExternalSourceToOpportunities < ActiveRecord::Migration[8.1]
  def change
    add_column :opportunities, :external_url, :string
    add_column :opportunities, :organizer, :string
    add_column :opportunities, :apply_by, :datetime
    add_column :opportunities, :checked_on, :date
    add_index :opportunities, :external_url
    change_column_null :opportunities, :duration_minutes, true
  end
end
