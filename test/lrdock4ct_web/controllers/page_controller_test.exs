defmodule Lrdock4ctWeb.PageControllerTest do
  use Lrdock4ctWeb.ConnCase

  test "GET /", %{conn: conn} do
    conn = get(conn, ~p"/")
    assert html_response(conn, 200) =~ "Peace of mind from prototype to production"
  end
end
