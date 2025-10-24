defmodule Lrdock4ctWeb.Plugs.FetchCurrentUser do
  import Plug.Conn
  alias Lrdock4ct.Accounts

  def init(opts), do: opts


  def call(conn, _opts) do
    admin_id = get_session(conn, :admin_id)
    admin_username = get_session(conn, :admin_username)

    if admin_id && admin_username do
      assign(conn, :admin_name, admin_username)
    else
      assign(conn, :admin_name, nil)
    end
  end
end
