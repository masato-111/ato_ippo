require "test_helper"
require "rake"

class ExternalOpportunityTest < ActionDispatch::IntegrationTest
  setup do
    travel_to Time.zone.local(2026, 12, 26, 12)
    Rails.application.load_tasks if Rake::Task.tasks.empty?
    capture_io { 2.times { Rake::Task["opportunities:import"].execute } }
  end

  test "2回取り込んでも増えず、全部のページが開く" do
    assert_equal 15, Opportunity.count
    assert_equal 15, Opportunity.open_now.count
    Opportunity.find_each do |opportunity|
      get opportunity_path(opportunity)
      assert_response :success
      assert_select "a[href=?][rel~=noopener]", opportunity.external_url
      assert_select "button", text: "応募する", count: 0
    end
  end

  test "締切や開催日が過ぎたら一覧から消える" do
    travel_to Time.zone.local(2027, 1, 13, 12)
    assert_not Opportunity.open_now.exists?(category: "career", transport_support: true)
    travel_to Time.zone.local(2027, 2, 1, 12)
    assert Opportunity.open_now.all? { |opportunity| opportunity.starts_at.nil? }
  end

  test "予定に入れて、参加すると実現率に数えられる" do
    student = User.create!(email_address: "s@example.com", password: "password1", nickname: "s", role: :student)
    post session_path, params: { email_address: student.email_address, password: "password1" }
    help_request = student.help_requests.create!(title: "宇宙", category: "science", barriers: %w[money distance],
                                                 review_status: :approved)
    opportunity = help_request.matching_opportunities.first
    post opportunity_entries_path(opportunity), params: { help_request_id: help_request.id }
    follow_redirect!
    assert_select "a[href=?]", opportunity.external_url
    patch attend_entry_path(Entry.last)
    assert_equal 100.0, HelpRequest.realization_rate
  end

  test "httpsでないURLは登録できない" do
    opportunity = Opportunity.first
    opportunity.external_url = "javascript:alert(1)"
    assert_not opportunity.valid?
  end
end
