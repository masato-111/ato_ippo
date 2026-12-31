require "test_helper"

class StepHelperTest < ActionView::TestCase
  test "リクエストの進み具合を歩数で返す" do
    student = users(:one)
    provider = users(:two)
    help_request = student.help_requests.create!(title: "宇宙を学びたい", category: "science", barriers: %w[money])
    assert_equal 1, steps_done(help_request)

    help_request.approved!
    assert_equal 2, steps_done(help_request)

    proposal = help_request.proposals.create!(provider: provider, title: "相談", description: "内容", duration_minutes: 30,
                                              schedule: "土曜", join_info: "URL")
    assert_equal 2, steps_done(help_request.reload) # 審査前の提案は数えない

    proposal.approved!
    assert_equal 3, steps_done(help_request.reload)

    proposal.attended!
    assert_equal 4, steps_done(help_request.reload)
  end

  test "歩数に合わせて掛け声が変わる" do
    assert_equal %w[いちについて いちについて よーい ドン！], (1..4).map { |done| step_call(done) }
  end
end
