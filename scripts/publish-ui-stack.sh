#!/usr/bin/env bash
set -e

cd "$(dirname "$0")/.."

BRANCH="${1:-feat/ui-scaffold}"

ahead_on_branch() {
  git rev-parse --verify "$BRANCH" >/dev/null 2>&1 &&
    [ "$(git rev-list --count main.."$BRANCH" 2>/dev/null || echo 0)" -gt 0 ]
}

if ahead_on_branch; then
  echo "Branch $BRANCH already has commits. Pick another name or push that branch."
  exit 1
fi

if git rev-parse --verify "$BRANCH" >/dev/null 2>&1; then
  git checkout "$BRANCH"
  echo "Continuing on existing branch $BRANCH (no commits yet)."
else
  git checkout main

  if ! git fetch origin main; then
    echo "git fetch failed (network or auth)."
    exit 1
  fi

  if [ "$(git rev-parse main)" != "$(git rev-parse origin/main)" ]; then
    if ! git pull --autostash --ff-only origin main; then
      echo "git pull failed; stash or commit local edits, sync main, then re-run."
      exit 1
    fi
  else
    echo "main already matches origin/main (pull skipped)."
  fi

  git checkout -b "$BRANCH"
fi

need=(
  .gitignore
  pubspec.yaml
  pubspec.lock
  lib/main.dart
)
for p in "${need[@]}"; do
  if [ ! -e "$p" ]; then
    echo "Missing $p — restore Flutter project files before running this script."
    exit 1
  fi
done

c() {
  git add "$@"
  if git diff --cached --quiet; then
    echo "Nothing staged for: $*"
    exit 1
  fi
  git commit -m "$MSG"
}

MSG='Add Flutter project tooling and dependency manifest.'
tooling=(.gitignore .metadata analysis_options.yaml pubspec.yaml pubspec.lock)
[[ -f mise.toml ]] && tooling+=(mise.toml)
c "${tooling[@]}"

MSG='Add Android embed and Gradle wiring.'
c android/

MSG='Add iOS embed and Xcode project files.'
c ios/

MSG='Add Linux desktop embed.'
c linux/

MSG='Add macOS desktop embed.'
c macos/

MSG='Add Windows desktop embed.'
c windows/

MSG='Add web host, PWA metadata, and spellcheck styling hooks.'
c web/

MSG='Bundle brand assets and Inter font files.'
c assets/

MSG='Introduce monochrome palette and theme registry.'
c lib/theme/app_palette.dart lib/theme/palette_registry.dart

MSG='Wire ThemeController, assembled theme, and fade transitions.'
c lib/theme/theme_controller.dart lib/theme/app_theme.dart lib/theme/app_page_transitions.dart lib/theme/fade_page_transitions.dart

MSG='Add shared chrome widgets for dividers, wordmark, and menu labels.'
c lib/widgets/hairline.dart lib/widgets/wordmark.dart lib/widgets/menu_label.dart

MSG='Add button primitives with consistent press and hover behavior.'
c lib/widgets/app_button.dart lib/widgets/app_pressable.dart lib/widgets/circle_button.dart

MSG='Centralize Lucide mappings, theme toggle, and sidebar rail icon.'
c lib/widgets/app_icons.dart lib/widgets/theme_toggle.dart lib/widgets/sidebar_lines_icon.dart

MSG='Add splash screen with routed handoff to auth.'
c lib/features/splash/splash_screen.dart

MSG='Add mock Google auth screen for the UI-only phase.'
c lib/features/auth/auth_screen.dart

MSG='Add model install flow UI with mocked progress.'
c lib/features/model_install/model_install_screen.dart

MSG='Add chat domain models, controller, and in-memory persistence scaffolding.'
c lib/features/chat/chat_models.dart lib/features/chat/chat_controller.dart lib/features/chat/chat_store.dart lib/features/chat/chat_kv.dart lib/features/chat/chat_kv_memory.dart lib/features/chat/chat_kv_web.dart

MSG='Add chat header, expandable sidebar, rail, and profile menu.'
c lib/features/chat/widgets/chat_header.dart lib/features/chat/widgets/chat_sidebar.dart lib/features/chat/widgets/chat_sidebar_rail.dart lib/features/chat/widgets/profile_menu.dart

MSG='Add composer and attach menu with overlay dismiss behavior.'
c lib/features/chat/widgets/chat_composer.dart lib/features/chat/widgets/composer_attach_menu.dart

MSG='Add thread view with inline user message edit affordances.'
c lib/features/chat/widgets/chat_thread.dart

MSG='Add per-message copy, edit, retry, and branch actions.'
c lib/features/chat/widgets/message_actions.dart

MSG='Assemble chat screen layout with responsive sidebar and navigation hooks.'
c lib/features/chat/chat_screen.dart

MSG='Wire go_router routes and FrontalApp entry with shared controllers.'
c lib/routing/app_router.dart lib/routing/app_navigation.dart lib/app.dart lib/main.dart

MSG='Add widget tests for splash, profile, new chat, and message actions.'
c test/widget_test.dart

MSG='Add golden tests for auth, install, and chat layouts.'
c test/golden_test.dart test/goldens/

MSG='Document stack, local run notes, and known platform quirks.'
c README.md

MSG='Add Cursor rules for UI priority, Dart style, and git policy.'
c .cursor/rules/

MSG='Add stacked-commit publish helper for feature branches.'
c scripts/publish-ui-stack.sh

git status
echo ""
echo "Done: $(git rev-list --count main..HEAD) commits on $BRANCH"
echo "Next (run only after the script above succeeds):"
echo "  cd $(pwd)"
echo "  eval \"\$(mise activate bash)\"   # or: mise exec -- flutter test ..."
echo "  mise exec -- flutter test test/widget_test.dart"
echo "  git push -u origin HEAD"
echo '  gh pr create --title "Flutter UI scaffold: auth, install, and chat" --body "Summary + test plan"'