defmodule Lrdock4ctWeb.PublicResourcesLive do
  use Lrdock4ctWeb, :live_view
  #alias Lrdock4ct.Resources

  IO.inspect(__MODULE__, label: "LiveView carregado:")
  def mount(_params, session, socket) do
    admin_name = Map.get(session, "admin_username")

    {:ok,
     socket
     |> assign(:admin_name, admin_name)
     |> assign(:page_title, "Learning Resources")}
  end

  def render(assigns) do
    ~H"""
    <style>
      table, th, td {
        border: 1px solid #d1d5db; /* gray-300 */
        border-collapse: collapse;
      }
    </style>

    <div class="bg-[#dde1f1] min-h-screen p-10">
      <h1 class="text-3xl text-center font-bold mb-8">LRDock4CT</h1>

      <div class="max-w-xl mx-auto mb-6">
        <input
          type="text"
          placeholder="Search Learning Resource"
          class="w-full px-5 py-3 rounded-full shadow focus:outline-none"
        />
      </div>

      <div class="overflow-x-auto shadow rounded-b">
        <div style="background-color: #657094;" class="text-white px-6 py-4 flex justify-between items-center rounded-t-md shadow">
          <!-- Título -->
          <h2 class="text-lg font-semibold">Learning Resources</h2>
          <div class="flex items-center space-x-6">
            <button class="flex items-center bg-gray-200 text-black font-medium px-4 py-2 rounded hover:bg-[#cbd0ea] transition">
              <Heroicons.bars_3 mini class="w-5 h-5" />
              <span>Filter</span>
            </button>
            <.link navigate={~p"/resources/new"} class="flex items-center hover:bg-green-700 text-white px-4 py-2 rounded transition" style="background-color: #1F9149;">
              <Heroicons.plus_circle mini class="w-5 h-5" />
              <span>Add Resource</span>
            </.link>
          </div>
        </div>
        <table class="w-full  table-auto text-left">
          <thead>
            <tr>
              <th class="p-3">Title</th>
              <th class="p-3">Categories</th>
              <th class="p-3">Language</th>
              <th class="p-3">Scholar Years</th>
              <th class="p-3">View Details</th>
            </tr>
          </thead>
        </table>
      </div>
    </div>
    """
  end
end

#{:ok, assign(socket, resources: resources, page_title: "Learning Resources")}
