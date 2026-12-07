#r "nuget: YamlDotNet, 18.1.0"
#load "SkillInstaller.fs"

open System
open System.IO
open SkillInstaller

let equal expected actual =
    if expected <> actual then
        failwithf "Expected %A, got %A" expected actual

let throwsContaining (expected: string) action =
    let error =
        try
            action ()
            None
        with ex ->
            Some ex

    match error with
    | Some error when error.Message.Contains expected -> ()
    | _ -> failwithf "Expected an error containing %A, got %A" expected error

// Mock gh so tests never download skills or modify user configuration.
let fixture code =
    let calls = ResizeArray<string list>()
    let output = ResizeArray<string>()

    let gh args =
        calls.Add args
        code

    gh, calls, output

let skills =
    File.ReadAllText(Path.Combine(__SOURCE_DIRECTORY__, "skills.yml"))
    |> parseManifest

let defaults = { WhatIf = false }

let tests =
    [ "overwrites installed skills by default",
      fun () ->
          let gh, calls, output = fixture 0
          let options = parseArgs [||] |> Option.get
          install gh output.Add options skills
          equal skills.Length calls.Count

          for args in calls do
              equal "--force" (List.last args)

      "installs manifest skills for universal user scope with --force",
      fun () ->
          let gh, calls, output = fixture 0
          install gh output.Add defaults skills

          let expected =
              [ for skill in skills ->
                    [ "skill"; "install"; skill.Repository; skill.Name; "--agent"; "universal"; "--scope"; "user"; "--force" ] ]

          equal expected (Seq.toList calls)
          equal 0 output.Count

      "--what-if previews every forced install without invoking gh",
      fun () ->
          let gh, calls, output = fixture 0
          let options = parseArgs [| "--what-if" |] |> Option.get
          install gh output.Add options skills
          equal 0 calls.Count
          equal skills.Length output.Count

          for line in output do
              equal true (line.StartsWith "What if: gh skill install ")
              equal true (line.Contains " --agent universal --scope user ")
              equal true (line.EndsWith " --force")

      "stops immediately and reports failed installs",
      fun () ->
          let gh, calls, output = fixture 17
          let first = List.head skills

          throwsContaining
              $"Failed to install {first.Repository}/{first.Name} for universal (user scope) (gh exited with 17)."
              (fun () -> install gh output.Add defaults skills)

          equal 1 calls.Count

      "explains the prerequisite when gh is missing",
      fun () ->
          let previousPath = Environment.GetEnvironmentVariable "PATH"

          try
              Environment.SetEnvironmentVariable("PATH", "")

              throwsContaining
                  "GitHub CLI (gh) is required. Install a version with 'gh skill install' support and run 'gh auth login'."
                  (fun () -> install runGh ignore defaults skills)
          finally
              Environment.SetEnvironmentVariable("PATH", previousPath)

      "parses install and preview options",
      fun () ->
          equal (Some defaults) (parseArgs [||])
          equal (Some { WhatIf = true }) (parseArgs [| "--what-if" |])

      "supports help and rejects unknown arguments",
      fun () ->
          equal None (parseArgs [| "--help" |])

          for args in
              [ [| "--oops" |]
                [| "unexpected" |]
                [| "--force" |]
                [| "--force"; "--what-if" |]
                [| "--what-if"; "--force" |]
                [| "--help"; "--what-if" |] ] do
              throwsContaining usage (fun () -> parseArgs args |> ignore)

      "expands repository skill lists in manifest order",
      fun () ->
          let yaml =
              "- repository: owner/first\n  skills: [alpha, beta]\n"
              + "- repository: owner/second\n  skills:\n    - gamma\n"

          equal
              [ { Repository = "owner/first"; Name = "alpha" }
                { Repository = "owner/first"; Name = "beta" }
                { Repository = "owner/second"; Name = "gamma" } ]
              (parseManifest yaml)

      "parses YAML comments, quoted values and reordered fields",
      fun () ->
          equal
              [ { Repository = "owner/repo"; Name = "example" } ]
              (parseManifest "# Skills\n- skills: ['example']\n  repository: \"owner/repo\"\n")

      "accepts an empty manifest list",
      fun () ->
          let gh, calls, output = fixture 0
          install gh output.Add defaults (parseManifest "[]")
          equal 0 calls.Count

      "rejects missing, null and blank fields",
      fun () ->
          for yaml in
              [ "- repository: owner/repo"
                "- skills: [example]"
                "- repository: null\n  skills: [example]"
                "- repository: ' '\n  skills: [example]"
                "- repository: owner/repo\n  skills: null"
                "- repository: owner/repo\n  skills: []"
                "- repository: owner/repo\n  skills: [null]"
                "- repository: owner/repo\n  skills: ['']"
                "- repository: owner/repo\n  skills: [' ']"
                "- null" ] do
              throwsContaining
                  "Each entry in skills.yml must specify a repository and a non-empty skills list with non-blank names."
                  (fun () -> parseManifest yaml |> ignore)

      "rejects empty or malformed manifests before installing anything",
      fun () ->
          for yaml in
              [ ""
                "repository: owner/repo"
                "- example"
                "- [unterminated"
                "- repository: owner/repo\n  skill: example"
                "- repository: owner/repo\n  skills: example"
                "- repository: [owner/repo]\n  skills: [example]"
                "- repository: owner/repo\n  skills: [{name: example}]"
                "- repository: owner/first\n  skills: [valid]\n- repository: owner/second\n  skills: [null]" ] do
              let gh, calls, output = fixture 0
              throwsContaining "" (fun () -> parseManifest yaml |> install gh output.Add defaults)
              equal 0 calls.Count ]

for name, test in tests do
    test ()
    printfn "PASS %s" name

printfn "%d tests passed." tests.Length
