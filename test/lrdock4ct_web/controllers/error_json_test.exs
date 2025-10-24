defmodule Lrdock4ctWeb.ErrorJSONTest do
  use Lrdock4ctWeb.ConnCase, async: true

  test "renders 404" do
    assert Lrdock4ctWeb.ErrorJSON.render("404.json", %{}) == %{errors: %{detail: "Not Found"}}
  end

  test "renders 500" do
    assert Lrdock4ctWeb.ErrorJSON.render("500.json", %{}) ==
             %{errors: %{detail: "Internal Server Error"}}
  end
end
