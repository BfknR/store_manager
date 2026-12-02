# API key restrictions

On 2026-12-02 the Firebase API keys of `store-manager-ajproductions` were limited to the app's own builds. All three keys still allow only the 27 Firebase APIs listed in `rollback-api-targets.yaml`.

| Key | Key ID | Restriction |
|---|---|---|
| Android | `b4887a73-ec7e-412a-a21c-dc668c4a0574` | package `dev.ajproductions.storemanager` + debug SHA-1 `5F:5B:5E:AC:7C:37:47:FD:F5:62:B6:CB:A3:BD:C1:9A:FB:38:24:C8` |
| iOS | `d94456cc-84d6-487a-9483-d49fbb17819a` | bundle ID `dev.ajproductions.storemanager` |
| Browser | `fb99289c-a8a0-429a-9975-31d8f1bfc24b` | referrers `http://localhost:*/*`, `http://localhost:8080/*` (added the same day: the port wildcard doesn't match real ports, so web builds were blocked) and `https://storemanager.ajproductions.dev/*` (the public web demo) |

`api-keys-backup.json` is the output of `gcloud services api-keys list` before the change. It holds key settings only, not the key strings.

## Roll back a key

This removes the app restriction and keeps the API limits. Run it from the project root, with the key's ID in place of `KEY_ID`:

```bash
gcloud services api-keys update KEY_ID --project=store-manager-ajproductions --flags-file=firebase/api-keys/rollback-api-targets.yaml
```

## Add another build or domain

Use `--append` so the existing restrictions and API limits stay:

```bash
gcloud services api-keys update b4887a73-ec7e-412a-a21c-dc668c4a0574 --project=store-manager-ajproductions --append --allowed-application=sha1_fingerprint=RELEASE_SHA1,package_name=dev.ajproductions.storemanager
```

```bash
gcloud services api-keys update fb99289c-a8a0-429a-9975-31d8f1bfc24b --project=store-manager-ajproductions --append --allowed-referrers="https://your-domain/*"
```

## Firebase Auth authorized domains

The web demo's domain `storemanager.ajproductions.dev` is also in Firebase Auth's authorized domains (Authentication → Settings in the console), next to `localhost` and the two default Firebase domains.
