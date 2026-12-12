# Real application walkthrough recording

This folder contains recording/document-generation tools, not application mocks.
Actual Vendor and Customer Android recordings are now captured, alongside the Admin browser recording. The retry uses the isolated AVD with host graphics, Vulkan disabled and short native screenrecord segments. The prior emulator disconnect cause is not proven. Final files and decode/hash evidence are listed in `../../walkthroughs/DELIVERABLES.json`. Full requested feature coverage remains incomplete; provider and protected-screen limitations are explicit. Do not reuse old `build/partner-video` preview movies as evidence of working software.

## Current outputs

- `../../walkthroughs/Admin_Workflow.mp4`: actual moving browser capture, 1080p/25fps, readable English captions.
- `../../walkthroughs/Admin_Workflow.srt`: matching captions.
- `../../walkthroughs/Vendor_Workflow.mp4` and `Customer_Workflow.mp4`: actual moving Android captures with English captions; companion SRT files included.
- `../../walkthroughs/Vendor_Mobile_Walkthrough.mp4` and `Customer_Mobile_Walkthrough.mp4`: phone-friendly 720×1600 portrait versions of the same native chapters.
- `../../walkthroughs/Complete_Software_Walkthrough.mp4`: compilation of actual role footage, interleaving the Customer order, Vendor action and Customer status update. The filename does not certify complete feature coverage.
- `../../Software_Flow_Document.pdf`, `../../Screen_Sequence.md`, `../../FINAL_SOFTWARE_DOCUMENTATION.md`.
- `../../walkthroughs/DELIVERABLES.json`: explicit CREATED/NOT_CREATED state.

The filmed Admin actions are manual KYC approval, BUSINESS plan assignment/activation and FAQ publication. Other pages are tours, not proof that every administrative mutation was recorded. Dummy onboarding/documents/accounts were prepared through API calls before filming; the film does not claim fresh registration/setup was entered through the UI. Automatic PAN/DigiLocker and paid checkout are not implemented. Protected native onboarding/KYC cannot be filmed by disabling FLAG_SECURE.

The mobile footage records actual OTP login (entry omitted), product creation, explicit Customer account linking, bill review, cash-on-delivery order submission, Vendor acceptance/packing, Customer visibility of PREPARING, an offline customer creation and profile save/persistence. The sample delivery slot was prepared through the actual settings API, not filmed as UI entry. POS, reports, recurring subscriptions and other modules are tours where no completed mutation is stated. No real delivery, cash collection, recurring generation or online payment is inferred.

Current retry tools: `supervise_emulator.py` keeps exit diagnostics; `mobile_steps.py ROLE steps.json` runs reviewed UI steps; `record_customer.py` / `record_vendor.py --login` pause for OTP entry; `render_mobile.py ROLE` edits real recordings into captioned chapters; `quality_frames.py` extracts review frames; `assemble_complete.py` compiles existing actual role movies; `document_mobile.py` replaces the old Admin-only document generator. A motionless native capture can omit repeated frames; the edit may hold its actual last frame for caption reading. No fabricated movement or mock screen is introduced.

Final export order: finish capture, run `render_mobile.py VENDOR` and `render_mobile.py CUSTOMER`, review `quality_frames.py`, run `verify_recording.py`, `assemble_complete.py`, `prepend_overview.py`, `render_portrait.py`, `document_mobile.py` and `node tools/walkthrough/verify_pdf.cjs`. Run from the repository root, prefix Python tools with `python tools/walkthrough/`. `prepend_overview.py` intentionally refuses duplicate introduction insertion. Rendered chapter timings are shared by portrait and landscape exports. The current PDF has 103 pages and 86 actual chapter images; role movies have 33 Vendor, 30 Customer and 23 Admin chapters. All final movie decode exits are zero. The documentation records coverage gaps rather than declaring every feature complete.

## Tools already available in this workspace

Python with Playwright, local Chrome, installed Flutter/Android SDK/PostgreSQL, the existing compiled API/Admin builds, and cached FFmpeg/Pillow under `build/partner-video/tools`. Only those tool libraries are reused; no preview images/video enter the new recording. No new application dependency was added. `WALKTHROUGH_FFMPEG` can select an existing FFmpeg binary if the cache moves.

Run commands from `D:\supplybiz`. All runtime secrets and tokens are kept under the owner-protected `build/software-walkthrough/private`; do not print, film, commit or share it.

## Prepare the isolated actual application

1. Fresh setup only: `node tools/walkthrough/provision-demo.cjs`. It refuses an existing database or runtime role and never resets the actual application database. The current demo database already exists, so skip this step for this workspace's current run.
2. Start `node tools/walkthrough/demo-server.cjs` in a terminal. This runs the tested compiled API on loopback port 18790 with an explicitly test-only local OTP capture provider. Real SMS is not sent. DEMONSTRATION ONLY consent text is seeded in this separate test DB; production approved legal text is still pending.
3. Start `node tools/walkthrough/start-admin.cjs` in another terminal. This serves the actual built Admin at `http://127.0.0.1:18791`.
4. The current fixtures already exist. For a new take requiring a fresh pending KYC case, run `node tools/walkthrough/seed-workflows.cjs --new-session`. It makes new dummy accounts/documents through the real API and updates private actor state. It does not delete prior audit/history. Do not rerun the old default fixture preparation against the same existing contact.
5. For current dummy account numbers, read only the `mobile` properties in private `actors.json` off camera. Do not print the entire file: it also holds test session tokens.

## Reproduce the Admin capture

With a fresh pending KYC fixture, run:

~~~powershell
python tools/walkthrough/record_admin.py
python tools/walkthrough/render_admin.py
python tools/walkthrough/verify_recording.py
python tools/walkthrough/document.py
~~~

The recorder clicks real forms and links. Password/TOTP input is masked and covered; bank/PAN/UPI values are blurred before screenshots/recording. It uses a pre-enrolled dummy authenticator so no setup secret is rendered. Captions explain manual allotment vs unimplemented automatic payment. Output files of the same name are replaced on a new successful take; archive prior deliverables first if needed. `admin-error.json` marks a failed take; an existing old movie does not prove a failed new take succeeded.

## Reproduce native Vendor/Customer capture on a stable TEST device

Use a clean dedicated Android test device/profile with USB debugging, never a personal logged-in account. The script installs the dev package without clearing data; do not install it over real app data on a primary phone. No phone was connected for the current run.

1. Connect/authorize the test device; find its serial with `adb devices -l`.
2. Run `./tools/walkthrough/prepare_mobile.ps1 -Serial TEST_SERIAL`. It builds the real unchanged app for the isolated API using USB reverse on port 18790. Application source and the real `.env` are unchanged.
3. Film each chapter with Start, perform the real clicks, then Pause. Each chapter is limited to 180 seconds; start a new chapter before the limit.

~~~powershell
./tools/walkthrough/manual_record.ps1 -Serial TEST_SERIAL -Role Vendor -Action Start -Title 'Sign in' -Caption 'Actual application; shared registration/login flow; dummy account.'
# Perform the real UI interaction. Pause BEFORE filling any OTP/password/private field.
./tools/walkthrough/manual_record.ps1 -Serial TEST_SERIAL -Role Vendor -Action Pause
# With the real empty OTP screen open and EVERY recorder stopped:
python tools/walkthrough/private_submit_otp.py --serial TEST_SERIAL --role Vendor
# Wait until the OTP screen has gone, then resume a new chapter:
./tools/walkthrough/manual_record.ps1 -Serial TEST_SERIAL -Role Vendor -Action Start -Title 'Dashboard' -Caption 'Manually verified Vendor with an Admin-assigned plan; no payment claimed.'
./tools/walkthrough/manual_record.ps1 -Serial TEST_SERIAL -Role Vendor -Action Pause
~~~

Use `-Role Customer` and `--role Customer` for the Customer take. Private OTP entry is rejected while a native recorder is active and never prints the code. External cameras/other recorders must also be stopped manually. Do not show any code, password, account number, identity number, API key or real personal data.

4. Follow **every required operation** in `Screen_Sequence.md`, using the same Vendor/Customer/order relationship. Record fresh registration separately if claiming registration; signing into a prepared dummy account is not a recorded new-account creation.
5. Native onboarding/KYC screens intentionally block screenshots/capture. Keep that protection. If an authorized external camera can safely show an EMPTY protected form, record only that empty form, then stop for private entry. Otherwise document NOT CAPTURED. Never rebuild a fake screen or disable protection.
6. Finish each role only after actual footage is present:

~~~powershell
./tools/walkthrough/manual_record.ps1 -Serial TEST_SERIAL -Role Vendor -Action Finish
./tools/walkthrough/manual_record.ps1 -Serial TEST_SERIAL -Role Customer -Action Finish
~~~

Review every frame for privacy and verify navigation, statuses and persisted data. Native encoding does not certify feature coverage or privacy by itself. The previous emulator failed; native automation is not claimed reliable until a stable device completes the sequence.

## Complete-video assembly and PDF

Only after all three real role recordings are complete, privacy-reviewed and in the documented business order, run `python tools/walkthrough/assemble_complete.py`. It refuses to create a complete video if any role file is missing. Human review is still required: the concatenation script cannot determine if a fresh registration, protected step or cross-role interaction was actually filmed. Arrange/edit chapters into the correct onboarding → Admin approval/plan → Vendor daily work → Customer → combined interaction sequence before claiming a full end-to-end film.

`python tools/walkthrough/document.py` exports the PDF/Markdown from actual recorded screenshots and labels absent captures. Add the native screenshots/chapters and update coverage honestly when those are completed; the current documentation intentionally remains partial.

## Quality gate and cleanup

- Current full decode of Admin MP4 passes; resolution is 1920x1080, 25fps; captions are burned in and supplied as SRT. Selected encoded frames were visually inspected for readable layout/redaction.
- Recording verification compares 892 source files to the tested snapshot and checks real VERIFIED / ACTIVE BUSINESS state. The prior full test report remains authoritative for software acceptance.
- No video may claim automatic KYC/payment success before those integrations exist. Production KMS/legal/provider/device blockers remain open.
- Run `node tools/walkthrough/stop-demo.cjs` to revoke dummy sessions and close the isolated API; stop only the recording Admin process/terminal. Stop recording servers when finished; do not stop unrelated API/Admin processes. Remove only the recording test-device reverse mapping with `adb -s TEST_SERIAL reverse --remove tcp:18790`. Keep private fixtures out of deliverables.
