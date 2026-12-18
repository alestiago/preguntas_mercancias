# Deploy Repasar Admin to Cloud Run

Start with staging. Run commands from the **repository root** using Docker and the Google Cloud CLI. Check the active Google account with `gcloud auth list`. The app uses the Cloud Run service account for Firebase reads. Google Identity-Aware Proxy (IAP) handles staff sign-in and access.

## 1. Prepare the project

Use a billing-enabled Firebase project with Authentication and the default Firestore database. Choose the region and a staff Google account. Use a fresh image tag for each build.

```sh
PROJECT=repaso-stg
REGION=europe-west1
SERVICE=repasar-admin
STAFF=you@example.com
NUMBER=$(gcloud projects describe "$PROJECT" --format='value(projectNumber)')
RUNNER="$SERVICE@$PROJECT.iam.gserviceaccount.com"
IMAGE="$REGION-docker.pkg.dev/$PROJECT/admin/$SERVICE:$(date -u +%Y%m%d%H%M%S)"
AUDIENCE="/projects/$NUMBER/locations/$REGION/services/$SERVICE"
gcloud services enable run.googleapis.com iap.googleapis.com artifactregistry.googleapis.com firestore.googleapis.com identitytoolkit.googleapis.com --project="$PROJECT"
```

## 2. Create the registry and read-only identity once

```sh
gcloud artifacts repositories create admin --repository-format=docker --location="$REGION" --project="$PROJECT"
gcloud iam service-accounts create "$SERVICE" --project="$PROJECT"
for ROLE in roles/firebaseauth.viewer roles/datastore.viewer
do
  gcloud projects add-iam-policy-binding "$PROJECT" --member="serviceAccount:$RUNNER" --role="$ROLE"
done
```

These [Firebase Auth](https://docs.cloud.google.com/iam/docs/roles-permissions/firebaseauth) and [Firestore](https://docs.cloud.google.com/iam/docs/roles-permissions/firestore) viewer roles allow project-wide reads. Keep service account keys out of the image.

## 3. Build and publish

```sh
gcloud auth configure-docker "$REGION-docker.pkg.dev"
docker buildx build --platform linux/amd64 -f apps/admin/Dockerfile -t "$IMAGE" --push .
```

## 4. Deploy privately and enable IAP

```sh
gcloud run deploy "$SERVICE" --image="$IMAGE" --project="$PROJECT" --region="$REGION" \
  --service-account="$RUNNER" --no-allow-unauthenticated --iap \
  --set-env-vars="REPASAR_ADMIN_MODE=real,FIREBASE_PROJECT_ID=$PROJECT,IAP_AUDIENCE=$AUDIENCE"
```

Enable [IAP directly on Cloud Run](https://docs.cloud.google.com/run/docs/securing/identity-aware-proxy-cloud-run). For a project without an organization or for external accounts such as personal Gmail, complete the custom OAuth client setup in the IAP console. If first-time CLI setup is blocked, deploy privately without `--iap`, then enable IAP from Cloud Run → Security before granting access.

The server checks the signature, issuer, lifetime and [audience of the IAP assertion](https://docs.cloud.google.com/iap/docs/signed-headers-howto). The audience uses the numeric project number, region and service name. A missing or invalid assertion denies access.

## 5. Grant access and verify

Give the IAP service agent permission to invoke the service. Give each staff account or group access through IAP. Keep public access disabled.

```sh
gcloud run services add-iam-policy-binding "$SERVICE" --project="$PROJECT" --region="$REGION" \
  --member="serviceAccount:service-$NUMBER@gcp-sa-iap.iam.gserviceaccount.com" --role=roles/run.invoker
gcloud iap web add-iam-policy-binding --project="$PROJECT" --region="$REGION" \
  --resource-type=cloud-run --service="$SERVICE" --member="user:$STAFF" --role=roles/iap.httpsResourceAccessor
gcloud run services describe "$SERVICE" --project="$PROJECT" --region="$REGION" --format='value(status.url)'
```

Paste the HTTPS URL into **Admin (Real)** in VS Code. Verify the header shows the authorized email and staging accounts load. In a separate browser profile, confirm a Google account without access is denied. Repeat for `repaso-prod-9dcc3` with its own service account, audience and staff permissions.
