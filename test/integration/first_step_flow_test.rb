require "test_helper"

class FirstStepFlowTest < ActionDispatch::IntegrationTest
  def create_user(role, **attrs)
    User.create!(email_address: "#{role}-#{SecureRandom.hex(4)}@example.com", password: "password1",
                 nickname: role.to_s, role: role, **attrs)
  end

  def login(user)
    delete session_path
    post session_path, params: { email_address: user.email_address, password: "password1" }
  end

  setup do
    @student  = create_user(:student)
    @provider = create_user(:provider, organization_name: "団体", verified_at: Time.current)
    @admin    = create_user(:admin)
  end

  def create_opportunity(**attrs)
    @provider.opportunities.create!({ title: "講座", description: "内容", requirements: "なし", category: "science",
      cost: 0, online: true, beginner_ok: true, duration_minutes: 45, join_info: "秘密のURL", review_status: :approved }.merge(attrs))
  end

  test "リクエストから提案、参加までつながる" do
    login @student
    post help_requests_path, params: { help_request: { title: "宇宙を学びたい", category: "science", barriers: %w[money distance] } }
    help_request = HelpRequest.last
    assert_redirected_to help_request
    follow_redirect!
    assert_response :success

    login @provider
    get new_help_request_proposal_path(help_request)
    assert_response :not_found # 承認前は提案できない

    login @admin
    get admin_root_path
    assert_includes response.body, "宇宙を学びたい"
    patch admin_review_path(type: "HelpRequest", id: help_request.id), params: { decision: "approve" }

    login @provider
    get new_help_request_proposal_path(help_request)
    assert_response :success
    post help_request_proposals_path(help_request), params: { proposal: { title: "30分相談", description: "内容",
      cost: 0, online: "1", duration_minutes: 30, schedule: "土曜14時", join_info: "秘密のURL" } }
    proposal = Proposal.last

    login @admin
    patch admin_review_path(type: "Proposal", id: proposal.id), params: { decision: "approve" }
    assert_equal 0, HelpRequest.realization_rate

    login @student
    get mypage_path
    assert_includes response.body, "30分相談"
    assert_not_includes response.body, "秘密のURL"
    patch accept_proposal_path(proposal)
    follow_redirect!
    assert_includes response.body, "秘密のURL"
    patch attend_proposal_path(proposal)
    assert_equal 100.0, HelpRequest.realization_rate
  end

  test "壁を越えられる機会だけが表示される" do
    create_opportunity(title: "無料オンライン")
    create_opportunity(title: "有料オンライン", cost: 500)
    create_opportunity(title: "無料対面", online: false, location: "東京")
    create_opportunity(title: "交通費支援", online: false, location: "東京", transport_support: true)
    create_opportunity(title: "未承認", review_status: :in_review)
    create_opportunity(title: "終了済み", starts_at: 1.day.ago)

    get opportunities_path, params: { barriers: %w[money distance] }
    assert_response :success
    titles = Opportunity.search(barriers: %w[money distance]).map(&:title)
    assert_equal %w[無料オンライン 交通費支援].sort, titles.sort
    assert_not_includes response.body, "有料オンライン"
  end

  test "掲載された機会に応募し、受け入れ後に参加できる" do
    opportunity = create_opportunity
    login @student
    get opportunity_path(opportunity)
    assert_not_includes response.body, "秘密のURL"
    post opportunity_entries_path(opportunity)
    post opportunity_entries_path(opportunity)
    assert_equal 1, Entry.count

    login @provider
    get mypage_path
    assert_response :success
    patch accept_entry_path(Entry.last)

    login @student
    get mypage_path
    assert_includes response.body, "秘密のURL"
    patch attend_entry_path(Entry.last)
    assert Entry.last.attended?
  end

  test "権限のない操作はできない" do
    post registration_path, params: { user: { nickname: "a", email_address: "a@example.com", role: "admin",
      password: "password1", password_confirmation: "password1" } }
    assert User.find_by!(email_address: "a@example.com").student?

    get admin_root_path
    assert_response :not_found
    get new_opportunity_path
    assert_redirected_to root_path

    help_request = @student.help_requests.create!(title: "他人", category: "science", barriers: %w[money])
    get help_request_path(help_request)
    assert_response :not_found
    help_request.approved!
    proposal = help_request.proposals.create!(provider: @provider, title: "t", description: "d", duration_minutes: 30,
                                              schedule: "s", join_info: "j", review_status: :approved)
    patch accept_proposal_path(proposal)
    assert_response :not_found

    login @provider
    @provider.update!(verified_at: nil)
    get new_help_request_proposal_path(help_request)
    assert_redirected_to root_path
  end

  test "ログインなしで見られるページと、通報" do
    opportunity = create_opportunity
    [ root_path, opportunities_path, opportunity_path(opportunity), help_requests_path,
      new_registration_path, new_session_path ].each do |path|
      get path
      assert_response :success
    end
    get mypage_path
    assert_response :redirect

    login @provider
    get new_opportunity_path
    assert_response :success

    login @student
    get new_help_request_path
    assert_response :success
    get new_report_path(type: "Opportunity", id: opportunity.id)
    assert_response :success
    post reports_path(type: "Opportunity", id: opportunity.id), params: { report: { reason: "内容が違う" } }
    login @admin
    get admin_root_path
    assert_includes response.body, "内容が違う"
  end
end
