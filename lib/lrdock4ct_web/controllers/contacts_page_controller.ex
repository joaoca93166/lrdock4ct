defmodule Lrdock4ctWeb.ContactsPageController do
  use Lrdock4ctWeb, :controller

  def new(conn, _params) do
    render(conn, :new, error_message: nil)
  end

end
