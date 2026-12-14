{ cfg, pkgs, ... }:
let
  writePython = name: pkgs.writers.writePython3 name { doCheck = false; };
  renderer = writePython "lazygit-deltiff" ''
    import functools, itertools, json, os, re, subprocess, sys
    GIT = ["${pkgs.git}/bin/git", "diff", "--no-ext-diff"]
    DIFFT = ["${pkgs.difftastic}/bin/difft", "--display", "json", "--"]
    DELTA = ["${pkgs.delta}/bin/delta", "--dark", "--paging=never"]
    STYLES = "#010101 => minus-emph-style, #010102 => minus-style, #010201 => plus-emph-style, #010202 => plus-style"
    HUNK = re.compile(rb"^@@ -(\d+)(?:,\d+)? \+(\d+)(?:,\d+)? @@")
    PATH_ESCAPES = {byte: f"\\{byte:03o}" for byte in (*range(32), 127)} | {34: r'\"', 92: r"\\"}
    def git_path(value):
        return b'"%s"' % escaped if (escaped := value.decode("latin1").translate(PATH_ESCAPES).encode("latin1")) != value or b" " in value else value
    def patch_for(args, context):
        if len(args) == 1: return subprocess.check_output([*GIT, "--cc", "--", args[0]])
        name, old, _, old_mode, new, _, new_mode, *rename = map(os.fsencode, args)
        diff = subprocess.run([*GIT, "--no-index", "--no-textconv", "--no-color", f"-U{context}", "--", old, new], stdout=subprocess.PIPE)
        if diff.returncode != 1: diff.check_returncode()
        labels = git_path(b"a/" + name), git_path(b"b/" + (rename[0] if rename else name))
        header = b"diff --git %s %s\n" % labels + (rename[1].rstrip(b"\n") + b"\n" if rename else b"")
        header += next((line for applies, line in (
            (old_mode == b"000000" or old == b"/dev/null", b"new file mode %s\n" % new_mode),
            (new_mode == b"000000" or new == b"/dev/null", b"deleted file mode %s\n" % old_mode),
            (old_mode != new_mode, b"old mode %s\nnew mode %s\n" % (old_mode, new_mode)),
        ) if applies), b"")
        _, marker, tail = diff.stdout.partition(b"\n--- ")
        if marker: return header + b"--- %s\n+++ %s\n" % tuple(p if p == b"/dev/null" else l for p, l in zip((old, new), labels)) + tail.split(b"\n", 2)[2]
        if b"\nBinary files " in diff.stdout: return header + b"Binary files %s and %s differ\n" % labels
        return header if diff.stdout or rename or old_mode != new_mode else b""
    def paint(line, spans):
        marker, body = line[:1], line[1:]
        join = lambda ms, s: ms[:-1] + [(ms[-1][0], max(ms[-1][1], s[1]))] if ms and not body[ms[-1][1]:s[0]].strip() else ms + [s]
        spans = functools.reduce(join, spans, [])
        spans = [] if len(spans) == 1 and not (body[:spans[0][0]] + body[spans[0][1]:]).strip() else spans
        base, emph = (b"\x1b[38;2;1;%d;%dm" % (1 + (marker == b"+"), tone) for tone in (2, 1))
        pieces = (body[previous:start] + emph + body[start:end] + base
                  for previous, (start, end) in zip(itertools.chain((0,), (end for _, end in spans)), spans))
        return base + marker + b"".join(pieces) + body[spans[-1][1] if spans else 0:] + b"\x1b[0m"
    def mark(patch, result):
        sides = (b"-", b"+")
        tokens = {
            (marker, side["line_number"]): sorted((token["start"], token["end"]) for token in side["changes"])
            for row in itertools.chain.from_iterable(result.get("chunks", ()))
            for marker, side in ((b"-", row.get("lhs")), (b"+", row.get("rhs")))
            if side
        }
        numbers = itertools.accumulate(lines := patch.split(b"\n"), lambda ns, line: tuple(max(0, int(n) - 1) for n in hunk.groups())
            if (hunk := HUNK.match(line)) else tuple(n + (line[:1] in (side, b" ")) for side, n in zip(sides, ns)), initial=())
        return b"\n".join(paint(line, tokens.get((marker, state[sides.index(marker)]), ()))
            if state and marker in sides else line
            for line, state in zip(lines, numbers) for marker in (line[:1],))
    width, context, *args = sys.argv[1:]
    patch = patch_for(args, context) if args else b""
    if len(args) in (7, 9) and b"\n@@ -" in patch: patch = mark(patch, json.loads(subprocess.check_output([*DIFFT, *args], env=os.environ | {"DFT_UNSTABLE": "yes"})))
    sys.exit(subprocess.run([*DELTA, "--width", width, "--map-styles", STYLES], input=patch).returncode)
  '';
in
{
  programs.git = {
    enable = true;
    package = pkgs.git;
    signing.format = "ssh";
    settings = {
      user = {
        name = "Parsifa1";
        email = "li.aldric@gmail.com";
        signingkey = "~/.ssh/id_rsa.pub";
      };
      core.editor = "nvim";
      credential.helper = cfg.credentialHelper or "store --file $HOME/.config/git/credentials";
      commit.gpgsign = cfg.gpgSign or true;
    };
    ignores = [ ".DS_Store" ];
  };

  programs.lazygit = {
    enable = true;
    settings = {
      notARepository = "skip";
      gui = {
        nerdFontsVersion = "3";
        customIcons.extensions = {
          ".http" = {
            icon = "󰌷";
            color = "#f7a182";
          };
        };
      };
      git.diffRenderers = [
        {
          name = "Deltiff";
          type = "extDiff";
          command = "${renderer} {{width}} {{diffContext}}";
        }
      ];
      git.overrideGpg = true;
      customCommands = [
        {
          key = "P";
          loadingText = "pushing";
          context = "remoteBranches";
          description = "Push to remote branch";
          prompts = [
            {
              type = "menu";
              title = "How to push?";
              options = [
                { value = "push"; }
                { value = "push --force-with-lease"; }
                { value = "push --force"; }
              ];
            }
          ];
          command = "git {{index .PromptResponses 0}} {{.SelectedRemote.Name}} {{.SelectedRemoteBranch.Name}}";
        }
        {
          key = "p";
          loadingText = "pulling";
          context = "remoteBranches";
          description = "Pull from remote branch";
          command = "git pull {{.SelectedRemote.Name}} {{.SelectedRemoteBranch.Name}}";
        }
      ];
    };
  };
}
