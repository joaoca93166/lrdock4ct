defmodule Lrdock4ctWeb.LiveAuth do
  import Phoenix.LiveView
  import Phoenix.Component

  def on_mount(:require_admin, _params, session, socket) do
    if session["role"] == "admin" do
      {:cont, assign(socket, :admin_name, session["admin_username"])}
    else
      {:halt, redirect(socket, to: "/login")}
    end
  end

  def on_mount(:require_auth, _params, session, socket) do
    case session["role"] do
      nil ->
        {:halt, redirect(socket, to: "/admin/login")}
      role ->
        {:cont, socket
          |> assign(:admin_name, session["admin_username"])
          |> assign(:current_role, String.to_atom(role))}
    end
  end

  def on_mount(:require_admin_if_edit, _params, session, socket) do
    case socket.assigns.live_action do
      :edit ->
        if session["role"] == "admin" do
          {:cont, assign(socket, :admin_name, session["admin_username"])}
        else
          {:halt, redirect(socket, to: "/admin/login")}
        end
      _ ->
        {:cont, socket}
    end
  end
end
