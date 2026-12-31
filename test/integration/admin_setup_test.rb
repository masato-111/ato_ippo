require "test_helper"
require "rake"

class AdminSetupTest < ActiveSupport::TestCase
  setup { Rails.application.load_tasks if Rake::Task.tasks.empty? }
  teardown { ENV.delete("ADMIN_EMAIL"); ENV.delete("ADMIN_PASSWORD") }

  test "環境変数があるときだけ、管理者を1人用意する" do
    capture_io { Rake::Task["admin:setup"].execute }
    assert_equal 0, User.admin.count

    ENV["ADMIN_EMAIL"] = "boss@example.com"
    ENV["ADMIN_PASSWORD"] = "long-password"
    capture_io { 2.times { Rake::Task["admin:setup"].execute } }
    assert_equal 1, User.admin.count
    assert User.authenticate_by(email_address: "boss@example.com", password: "long-password").admin?
  end
end
