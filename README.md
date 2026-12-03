# Form & Function — Physiotherapy Patient Manager

A responsive, spreadsheet-style patient management app built with Vite and Supabase. Patient data starts empty. Sign-in, patient records and treatment history are backed by Supabase; browser storage is not used as the database.

## Set up Supabase

1. Create a Supabase project.
2. Open **SQL Editor** and run [`supabase/schema.sql`](supabase/schema.sql). This creates the patient and treatment-session tables, enables row-level security, and adds owner-only policies. The `patients` table is also added to Supabase Realtime.
3. In Supabase **Authentication → URL Configuration**, set the local site URL to `http://localhost:5173` and add your production URL to the redirect allow list. Decide whether to require email confirmation in **Authentication → Providers → Email**.
4. Copy `.env.example` to `.env` and fill in the project URL and **publishable/anon** key from **Project Settings → API**. Never put a service-role key in this browser application.
5. Install and run:

   ```sh
   npm install
   npm run dev
   ```

To publish, build with `npm run build` and deploy the generated `dist` directory to a static host. Configure the same two public environment variables on that host and add its URL to Supabase's allowed redirect URLs.

## Using the app

- Create a doctor login from the sign-in screen, then sign in. Supabase email confirmation rules apply.
- Add, edit, search, filter, sort, inspect, export, print or delete patient records. All database requests run as the signed-in user. Records from other users are denied by row-level security.
- Open a patient's profile to review their full details and treatment history or add a dated session note. Saving a session note updates the patient's session count and latest visit.
- Live changes from another signed-in device are reflected through Supabase Realtime. Reloading also loads the persistent database records.
- CSV and Excel workbooks are generated locally from records already fetched for the authenticated doctor.

The patient ID is a readable `PT-…` code generated when the form is saved. Database row IDs are UUIDs. All clinical and contact fields begin empty on a new installation; status defaults to Active and session count to zero.

## Privacy and deployment

Enable HTTPS on the deployed site. Keep Supabase email confirmation and account recovery settings appropriate for the clinic. Review backup and retention settings for your Supabase plan and clinic's obligations. The frontend contains only the Supabase URL and public anon/publishable key; database RLS is the access boundary. Do not disable RLS or deploy a service-role key to the browser.
