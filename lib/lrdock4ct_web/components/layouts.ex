defmodule Lrdock4ctWeb.Layouts do
  @moduledoc """
  This module holds different layouts used by your application.

  See the `layouts` directory for all templates available.
  The "root" layout is a skeleton rendered as part of the
  application router. The "app" layout is set as the default
  layout on both `use Lrdock4ctWeb, :controller` and
  `use Lrdock4ctWeb, :live_view`.
  """
  use Lrdock4ctWeb, :html

  import Phoenix.Controller, only: [get_csrf_token: 0]
  import Phoenix.VerifiedRoutes

  embed_templates "layouts/*"
end
