require "test_helper"

class RolePagesTest < ActionDispatch::IntegrationTest
  def login_as(role, **attrs)
    user = User.create!(email_address: "#{role}@example.com", password: "password1", nickname: role.to_s, role: role, **attrs)
    post session_path, params: { email_address: user.email_address, password: "password1" }
    user
  end

  test "管理者はログインすると管理画面が開く" do
    login_as :admin
    assert_redirected_to admin_root_url
    follow_redirect!
    assert_response :success
    assert_select ".role", "管理者"
  end

  test "ホストにはホスト用のホームとメニューが出る" do
    login_as :provider, organization_name: "団体", verified_at: Time.current
    get root_path
    assert_select "body.host"
    assert_select ".role", "ホスト"
    assert_select ".main-nav a", "掲載する"
    get mypage_path
    assert_select "h1", /ホストページ/
  end

  test "ゲストには掲載メニューも管理メニューも出ない" do
    login_as :student
    get root_path
    assert_select ".role", "ゲスト"
    assert_select ".main-nav a", text: "掲載する", count: 0
    assert_select ".main-nav a", text: "管理", count: 0
  end

  test "ホストの登録リンクではホストが選ばれている" do
    get new_registration_path(role: "provider")
    assert_select "input[value=provider][checked]"
  end
end
