defmodule Lrdock4ctWeb.AdminDashboardLive do
  use Lrdock4ctWeb, :live_view


  def mount(%{"admin_name" => name}, _session, socket) do
    {:ok, assign(socket, username: name)}
  end

  # Fallback se não for passado
  def mount(_params, _session, socket) do
    {:ok, assign(socket, username: "Admin")}
  end

  def render(assigns) do
    ~H"""
    <div class="flex h-screen">
      <aside class="bg-[#14264B] text-white w-64 flex flex-col items-start px-4 py-6">
        <div class="text-2xl font-bold mb-6">Logo</div>
        <nav class="space-y-4">
          <.link navigate={~p"/admin/dashboard"} class="flex items-center space-x-2 hover:underline"><Heroicons.pencil class="w-5 y-5"/><span>Resources</span></.link>
          <.link navigate={~p"/admin/dashboard/categories"} class="flex items-center space-x-2 hover:underline"><Heroicons.star class="w-5 y-5"/><span>Categories</span></.link>
          <.link navigate={~p"/admin/dashboard/courses"} class="flex items-center space-x-2 hover:underline"><Heroicons.book_open class="w-5 y-5"/><span>Courses</span></.link>
          <.link navigate={~p"/admin/dashboard/scholaryears"} class="flex items-center space-x-2 hover:underline"><Heroicons.calendar class="w-5 y-5"/><span>Scholar Years</span></.link>
          <.link navigate={~p"/admin/dashboard/languages"} class="flex items-center space-x-2 hover:underline"><Heroicons.microphone class="w-5 y-5"/><span>Languages</span></.link>
          <.link navigate={~p"/admin/dashboard/concepts"} class="flex items-center space-x-2 hover:underline"><Heroicons.light_bulb class="w-5 y-5"/><span>Concepts</span></.link>
          <.link navigate={~p"/admin/dashboard/relations"} class="flex items-center space-x-2 hover:underline"><Heroicons.link class="w-5 y-5"/><span>Relations</span></.link>
          <a href="#" class="flex items-center space-x-2 hover:underline"><Heroicons.academic_cap class="w-5 y-5"/><span>Curriculum</span></a>
          <.link navigate={~p"/admin/dashboard/triples"} class="flex items-center space-x-2 hover:underline"><Heroicons.cube class="w-5 y-5"/><span>Triples</span></.link>
        </nav>
      </aside>

      <main class="flex-1 bg-[#ECEFF9] p-10 overflow-y-auto">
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
          <table class="w-full  bg-white table-auto text-left">
            <thead style="background-color: #dbe1f5;">
              <tr>
                <th class="p-3">Title</th>
                <th class="p-3">Categories</th>
                <th class="p-3">Scholar Years</th>
                <th class="p-3">Actions</th>
              </tr>
            </thead>
          </table>
        </div>
      </main>
    </div>
    """
  end
end
