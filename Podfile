platform :ios, "18.0"

target "App" do
  # Static, so the pod becomes part of the app. There's no extra framework to embed and sign.
  use_frameworks! linkage: :static

  pod "SFSafeSymbols", "~> 7.0"

  target "AppTests" do
    inherit! :search_paths # the tests run inside the app, which already has the pod
  end
end
