# Publishing a stable version

1. Configure required reviewers on the GitHub environment `pub.dev`. In the
   pub.dev package administration page, verify automated publishing uses
   `nerdy-pro/flutter_number_editing_controller`, the same environment and
   the tag pattern `v{{version}}`. The verification job checks the public
   environment before allowing the release to proceed.
2. Run `bash tool/check_release.sh vX.Y.Z` with the proposed version. Review
   the example, changelog and dry-run archive. Wait for the pull request and
   main checks to pass before tagging the merged commit.
3. Push the exact stable tag. Confirm the tagged revision, both Flutter jobs
   and the clean checkout dry run succeeded. Approve the deployment only
   after reviewing the target version and archive.
4. Check the final publish job, then inspect
   [the published package](https://pub.dev/packages/number_editing_controller).
   Verify the latest version, SDK range, dependencies, README and changelog.
   If a check fails, investigate before retrying. Keep published tags intact.
