defmodule Lrdock4ctWeb.AdminDashboards.AdminConceptsLive do
  use Lrdock4ctWeb, :live_view
  alias Lrdock4ct.Ontology

  def mount(_params, _session, socket) do
    conceitos = Ontology.list_concepts()

    {:ok,
     assign(socket,
       conceitos: conceitos,
       editing_id: nil,
       edited_nome: nil,
       username: "Admin"
     )}
  end

  # Quando clicas "Edit"
  def handle_event("edit", %{"id" => id}, socket) do
    conceito = Enum.find(socket.assigns.conceitos, &("#{&1.id}" == id))
    {:noreply, assign(socket, editing_id: conceito.id, edited_nome: conceito.nome)}
  end

  # Quando clicas "Cancel"
  def handle_event("cancel_edit", _, socket) do
    {:noreply, assign(socket, editing_id: nil, edited_nome: nil)}
  end

  # Quando clicas "Save"
  def handle_event("save_edit", %{"_id" => id, "nome" => nome}, socket) do
    IO.inspect(%{id: id, nome: nome}, label: "🟢 save_edit params")

    conceito = Ontology.get_concept(id)

    case Ontology.update_concept(conceito, %{nome: nome}) do
      {:ok, _} ->
        {:noreply,
         socket
         |> assign(:conceitos, Ontology.list_concepts())
         |> assign(:editing_id, nil)
         |> assign(:edited_nome, nil)
         |> put_flash(:info, "Conceito atualizado com sucesso!")}

      {:error, _} ->
        {:noreply, put_flash(socket, :error, "Erro ao atualizar Conceito.")}
    end
  end

  # Quando clicas "Delete"
  def handle_event("delete", %{"id" => id}, socket) do
    conceito = Ontology.get_concept(id)
    {:ok, _} = Ontology.delete_concept(conceito)
    conceitos = Enum.reject(socket.assigns.conceitos, &(&1.id == conceito.id))
    {:noreply, assign(socket, conceitos: conceitos)}
  end

  def handle_event("update_nome", %{"nome" => nome}, socket) do
    {:noreply, assign(socket, :edited_nome, nome)}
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
            <h2 class="text-lg font-semibold">Concepts</h2>
            <div class="flex items-center space-x-6">
              <button class="flex items-center bg-gray-200 text-black font-medium px-4 py-2 rounded hover:bg-[#cbd0ea] transition">
                <Heroicons.bars_3 mini class="w-5 h-5" />
                <span>Filter</span>
              </button>
              <.link navigate={~p"/resources"} class="flex items-center hover:bg-green-700 text-white px-4 py-2 rounded transition" style="background-color: #1F9149;">
                <Heroicons.plus_circle mini class="w-5 h-5" />
                <span>Add Concept</span>
              </.link>
            </div>
          </div>
          <table class="w-full  bg-white table-auto text-left">
            <thead style="background-color: #dbe1f5;">
              <tr>
                <th class="p-3">Concept</th>
                <th class="p-3">Layer</th>
                <th class="p-3">Actions</th>
              </tr>
            </thead>
            <tbody>
              <%= for conceito <- @conceitos do %>
                <tr class="border-b hover:bg-gray-100 transition">
                  <%= if @editing_id == conceito.id do %>
                    <td colspan="2" class="p-3">
                      <form phx-submit="save_edit" phx-change="update_nome" class="flex justify-between items-center gap-3">
                        <input type="hidden" name="_id" value={conceito.id} />
                        <input
                          type="text"
                          name="nome"
                          value={@edited_nome || conceito.nome}
                          class="border rounded px-2 py-1 flex-1"
                          phx-debounce="300"
                        />
                        <div class="flex gap-2">
                          <button type="submit" class="bg-green-700 hover:bg-green-800 text-white px-3 py-1 rounded">
                            Save
                          </button>
                          <button type="button" phx-click="cancel_edit" class="text-gray-600">
                            Cancel
                          </button>
                        </div>
                      </form>
                    </td>
                  <% else %>
                    <td class="p-3 font-medium"><%= conceito.nome %></td>
                    <td class="p-3 font-medium"><%= conceito.camada %></td>
                    <td class="p-3 flex gap-3">
                      <button
                        phx-click="edit"
                        phx-value-id={conceito.id}
                        class="ml-2 bg-green-700 hover:bg-green-800 text-white px-3 py-1 rounded"
                      >
                        Edit
                      </button>
                      <button
                        phx-click="delete"
                        phx-value-id={conceito.id}
                        data-confirm="Are you sure?"
                        class="inline-flex items-center hover:bg-[rgb(183,28,28)] text-white px-3 py-1 rounded"
                        style="background-color: rgb(217,45,32)"
                      >
                        <Heroicons.trash mini class="w-4 h-4 mr-1 text-white" />
                        <span>Remove</span>
                      </button>
                    </td>
                  <% end %>
                </tr>
              <% end %>
            </tbody>
          </table>
        </div>
      </main>
    </div>
    """
  end
end
