defmodule Lrdock4ctWeb.FaqsPageController do
  use Lrdock4ctWeb, :controller

  def new(conn, _params) do
    render(conn, :new, error_message: nil)
  end

end
