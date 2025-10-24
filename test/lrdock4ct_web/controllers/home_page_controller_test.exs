defmodule Lrdock4ctWeb.HomePageControllerTest do
  use Lrdock4ctWeb.ConnCase

  import Lrdock4ct.WebFixtures

  @create_attrs %{}
  @update_attrs %{}
  @invalid_attrs %{}

  describe "index" do
    test "lists all homepage", %{conn: conn} do
      conn = get(conn, ~p"/homepage")
      assert html_response(conn, 200) =~ "Listing Homepage"
    end
  end

  describe "new home_page" do
    test "renders form", %{conn: conn} do
      conn = get(conn, ~p"/homepage/new")
      assert html_response(conn, 200) =~ "New Home page"
    end
  end

  describe "create home_page" do
    test "redirects to show when data is valid", %{conn: conn} do
      conn = post(conn, ~p"/homepage", home_page: @create_attrs)

      assert %{id: id} = redirected_params(conn)
      assert redirected_to(conn) == ~p"/homepage/#{id}"

      conn = get(conn, ~p"/homepage/#{id}")
      assert html_response(conn, 200) =~ "Home page #{id}"
    end

    test "renders errors when data is invalid", %{conn: conn} do
      conn = post(conn, ~p"/homepage", home_page: @invalid_attrs)
      assert html_response(conn, 200) =~ "New Home page"
    end
  end

  describe "edit home_page" do
    setup [:create_home_page]

    test "renders form for editing chosen home_page", %{conn: conn, home_page: home_page} do
      conn = get(conn, ~p"/homepage/#{home_page}/edit")
      assert html_response(conn, 200) =~ "Edit Home page"
    end
  end

  describe "update home_page" do
    setup [:create_home_page]

    test "redirects when data is valid", %{conn: conn, home_page: home_page} do
      conn = put(conn, ~p"/homepage/#{home_page}", home_page: @update_attrs)
      assert redirected_to(conn) == ~p"/homepage/#{home_page}"

      conn = get(conn, ~p"/homepage/#{home_page}")
      assert html_response(conn, 200)
    end

    test "renders errors when data is invalid", %{conn: conn, home_page: home_page} do
      conn = put(conn, ~p"/homepage/#{home_page}", home_page: @invalid_attrs)
      assert html_response(conn, 200) =~ "Edit Home page"
    end
  end

  describe "delete home_page" do
    setup [:create_home_page]

    test "deletes chosen home_page", %{conn: conn, home_page: home_page} do
      conn = delete(conn, ~p"/homepage/#{home_page}")
      assert redirected_to(conn) == ~p"/homepage"

      assert_error_sent 404, fn ->
        get(conn, ~p"/homepage/#{home_page}")
      end
    end
  end

  defp create_home_page(_) do
    home_page = home_page_fixture()
    %{home_page: home_page}
  end
end
