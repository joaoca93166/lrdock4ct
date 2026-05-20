defmodule Lrdock4ctWeb.LearningResourceLive do
  use Lrdock4ctWeb, :live_view
  alias Lrdock4ct.Ontology

  def mount(%{"id" => id}, _session, socket) do
    recurso = Ontology.get_recurso!(id)

    {:ok,
     socket
     |> assign(:recurso, recurso)
     |> assign(:page_title, recurso.title)}
  end

  def render(assigns) do
    ~H"""
    <style>
      [x-cloak] { display: none !important; }
    </style>



    <div class="min-h-screen bg-[#ECEFF9]">
      <main class="p-8">
        <div style="background-color:rgb(255, 255, 255);" class="space-y-6 text-black justify-center px-6 py-10 items-center rounded-t-md shadow">
          <div>
            <h1 class="text-3xl font-bold text-center"><%= @recurso.title %></h1>
          </div>

        </div>

        <div class="flex gap-2">
          <div class="flex-1">
            <table class="table-auto w-full text-base">
              <tbody>
                <tr>
                  <td class="p-2 font-semibold">Title</td>
                  <td class="p-2">
                    <%= @recurso.title %>
                  </td>
                </tr>

                <tr>
                  <td class="p-2 font-semibold">Category</td>
                  <td class="p-2">
                    <%= @recurso.category.nome %>
                  </td>
                </tr>
                <tr>
                  <td class="p-2 font-semibold">Type</td>
                  <td class="p-2">
                    <%= @recurso.type %>
                  </td>
                </tr>
                <tr>
                  <td class="p-2 font-semibold">Age</td>
                  <td class="p-2">
                    <div class="flex gap-6">
                      <div class="flex items-center gap-2">
                        <label for="min_age" class="text-sm font-medium">Mínima</label>
                        <%= @recurso.min_age %>
                      </div>
                      <div class="flex items-center gap-2">
                        <label for="max_age" class="text-sm font-medium">Máxima</label>
                        <%= @recurso.max_age %>
                      </div>
                    </div>
                  </td>
                </tr>
                <tr>
                  <td class="p-2 font-semibold">Learning Objective</td>
                  <td class="p-2">
                    <%= @recurso.objective %>
                  </td>
                </tr>

                <tr>
                  <td class="p-2 font-semibold">Description</td>
                  <td class="p-2">
                    <%= @recurso.description %>
                  </td>
                </tr>

                <tr>
                  <td class="p-2 font-semibold">Materials</td>
                  <td class="p-2">
                    <%= @recurso.materials %>
                  </td>
                </tr>

                <tr>
                  <td class="p-2 font-semibold">Subjects</td>
                  <td class="p-2">
                    <%= for subject <- @recurso.subjects do %>
                      <span><%= subject.nome %></span><%= unless subject == List.last(@recurso.subjects), do: ", " %>
                    <% end %>
                  </td>
                </tr>
                <tr>
                  <td class="p-2 font-semibold">Languages</td>
                  <td class="p-2">
                    <%= for language <- @recurso.languages do %>
                      <span><%= language.nome %></span><%= unless language == List.last(@recurso.languages), do: ", " %>
                    <% end %>
                  </td>
                </tr>

                <tr>
                  <td class="p-2 font-semibold">Scholar Years</td>
                  <td class="p-2">
                    <%= for year <- @recurso.individuos do %>
                      <span><%= year.nome %></span><%= unless year == List.last(@recurso.individuos), do: ", " %>
                    <% end %>
                  </td>
                </tr>

                <tr>
                  <td class="p-2 font-semibold">Requirements</td>
                  <td class="p-2">
                    <%= @recurso.requirements %>
                  </td>
                </tr>

                <tr>
                  <td class="p-2 font-semibold">Usage Rules</td>
                  <td class="p-2">
                    <%= @recurso.usage_rules %>
                  </td>
                </tr>

                <tr>
                  <td class="p-2 font-semibold">Evaluation Method</td>
                  <td class="p-2">
                    <%= @recurso.evaluation_method %>
                  </td>
                </tr>

                <tr>
                  <td class="p-2 font-semibold">Trains</td>
                  <td class="p-2">
                    <%= for concept <- @recurso.concepts do %>
                      <span><%= concept.nome %></span><%= unless concept == List.last(@recurso.concepts), do: ", " %>
                    <% end %>
                  </td>
                </tr>

                <tr>
                  <td class="p-2 font-semibold">Duration</td>
                  <td class="p-2">
                    <%= @recurso.duration %>
                  </td>
                </tr>


                <tr>
                  <td class="p-2 font-semibold">Neuroeducation Guidelines</td>
                  <td class="p-2">
                    <%= for guide <- @recurso.guidelines do %>
                      <span><%= guide.nome %></span><%= unless guide == List.last(@recurso.guidelines), do: ", " %>
                    <% end %>
                  </td>
                </tr>

                <tr>
                  <td class="p-2 font-semibold">Author</td>
                  <td class="p-2">
                    <%= @recurso.author %>
                  </td>
                </tr>
                <%= if @recurso.link do %>
                  <tr>
                    <td class="p-2 font-semibold">Link</td>
                    <td class="p-2">
                      <a href={"https://#{@recurso.link}"} target="_blank" rel="noopener noreferrer" class="text-blue-600 hover:underline">
                        {@recurso.link}
                      </a>
                    </td>
                  </tr>
                <% end %>
                <%= if @recurso.file_paths && @recurso.file_paths != [] do %>
                  <tr>
                    <td class="p-2 font-semibold">Files</td>
                    <td class="p-2 space-y-2">
                      <%= for path <- (@recurso.file_paths || []) do %>
                        <a href={path}
                          target="_blank"
                          class="inline-flex items-center px-3 py-1 bg-green-600 text-white rounded hover:bg-green-700">
                          ⬇ <%= Path.basename(path) %>
                        </a>
                      <% end %>
                    </td>
                  </tr>
                <% end %>
              </tbody>
            </table>
          </div>
          <div class="w-72">
            <%= if @recurso.cover_image_path do %>
              <div class="flex justify-center">
                <img src={@recurso.cover_image_path} class="w-full border-gray-300" />
              </div>
            <% end %>
          </div>

        </div>

      </main>
    </div>
    """
  end
end
