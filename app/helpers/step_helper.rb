# リクエストが参加までどこまで進んだかを「あと◯歩」で見せる
module StepHelper
  STEPS = [ "送った", "公開された", "機会が見つかった", "参加した" ].freeze

  # いまの歩数に合う掛け声
  def step_call(done)
    { 1 => "いちについて", 2 => "いちについて", 3 => "よーい", 4 => "ドン！" }.fetch(done)
  end

  def steps_done(help_request)
    return 4 if help_request.realized?
    return 1 unless help_request.approved?

    found = help_request.proposals.any?(&:approved?) || help_request.entries.any?
    found ? 3 : 2
  end
end
