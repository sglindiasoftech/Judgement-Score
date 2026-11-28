# Build Numbering, Tagging, and Restoration Protocol

Whenever the user requests a new build number or asks to restore to a previous build, you MUST adhere to the following standard:

## 1. Creating a New Build (e.g., Build 4, Build 5, ...)
1. **Update Build Version in Xcode Project Files**:
   - In `/Users/sethsandeep/Desktop/Judgement game/JudgementGame/JudgementGame.xcodeproj/project.pbxproj` and the inner copy `JudgementGame/JudgementGame.xcodeproj/project.pbxproj`, update `CURRENT_PROJECT_VERSION = <N>;`.
   - Ensure `Info.plist` maintains `$(CURRENT_PROJECT_VERSION)` for `CFBundleVersion`.
2. **Verify Compilation**:
   - Run a test/verification build via `xcodebuild -scheme "JudgementGame" -destination "generic/platform=iOS" build CODE_SIGNING_ALLOWED=NO` to guarantee clean compilation.
3. **Commit with Build Number**:
   - Stage all files in `JudgementGame`: `git add -A`
   - Commit: `git commit -m "Build <N>: <concise description of changes>"`
4. **Create Annotated Git Tag**:
   - Create a tag for this exact build:
     ```bash
     git tag -a build-<N> -m "Release Build <N>"
     ```
5. **Push Commits and Tags to GitHub**:
   - Push main branch and tags:
     ```bash
     git push origin main
     git push origin --tags
     ```

## 2. Restoring to a Specific Build
Whenever the user asks: *"restore to build <N>"* (e.g., "restore to build 3"):
1. Ensure the user's current changes are safely handled if necessary.
2. Checkout or hard reset to the corresponding tag:
   ```bash
   git reset --hard build-<N>
   ```
3. Verify project build version (`CURRENT_PROJECT_VERSION`) matches `<N>`.
4. Run a clean build or notify the user that the project has successfully been restored to Build `<N>`.
