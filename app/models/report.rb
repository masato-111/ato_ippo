class Report < ApplicationRecord
  TYPES = { "Opportunity" => Opportunity, "HelpRequest" => HelpRequest, "Proposal" => Proposal }.freeze

  belongs_to :reporter, class_name: "User"
  belongs_to :reportable, polymorphic: true

  validates :reason, presence: true

  scope :unresolved, -> { where(resolved_at: nil) }
end
