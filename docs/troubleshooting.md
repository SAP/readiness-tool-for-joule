# 🔧 Troubleshooting

The tool provides **diagnostic guidance**. It does not automatically activate services, generate missing business catalogues or assign roles in the underlying SAP system.

## Joule plug-in indicator is red

A red **Joule plug-in initialisation** indicator means the Joule plug-in was not detected or could not initialise successfully. This status is **independent** of the green/yellow/red capability health indicators. Verify the customer's Joule FLP configuration and initialisation, then re-check the indicator.

## A capability or scenario is critical (red)

A critical status means at least one required IBN target or API is **inactive**. Open **Scenario Detail**, identify the failing requirement and use **Resolve Errors**. For relevant SAP Fiori app warnings, open **Activation Summary** to inspect UI5 and OData dependencies. The guide points administrators to rapid activation procedures such as `STC01`/`STC02`; use approved SAP administration practices in your environment.

## A scenario shows warning (yellow)

The dependencies are active but at least one API or IBN target is **not authorised** for the user. Use **APIA** or **TMA**, save suitable selections and inspect the recommendations in **Resolve Errors**. Prefer exact API authorisation matches rather than overly broad wildcard grants.

## An authorised user still cannot complete a business action

The tool and CRA assess readiness and **basic access-related prerequisites**, not all functional, organisational, application-specific or data-level authorisations. If all basic checks pass, investigate those separate controls and the business process itself.

## Service Binding is missing or inactive after the abapGit import

In the SAP S/4HANA 2023 compatibility branch, the Service Binding `ZAPI_JOULECAPABILITY_O2` is **intentionally not delivered** through abapGit. It must be created manually in ADT after the pull is complete.

If the Service Binding is absent or inactive after import, this is expected behaviour. Follow the full procedure in the installation guide to create, activate and publish the binding:

1. Activate the Service Definition `ZAPI_JOULECAPABILITY` in ADT.
2. Create a new Service Binding named `ZAPI_JOULECAPABILITY_O2` with Binding Type **OData V2 - UI**.
3. Activate the new Service Binding (Ctrl+F3).
4. Publish the exposed OData service in the Service Binding editor.

See [Activate and publish the OData service](installation.md#3-activate-and-publish-the-odata-service) for the complete step-by-step procedure with video demonstration.

## abapGit reports differences for SMIM and SUSH objects

**Symptom:** During a subsequent abapGit Pull of an existing installation, abapGit proposes adding, updating, overwriting or deleting `SMIM` and `SUSH` objects.

**Cause:** Differences exist between the remote repository and the `SMIM` and `SUSH` objects generated locally in the target SAP system after the initial installation and activation.

**Resolution:** Deselect all objects of these two types before continuing with the Pull.

| Object type | Proposed action | Required action |
| --- | --- | --- |
| SMIM | Add, update, overwrite or delete | Deselect |
| SUSH | Add, update, overwrite or delete | Deselect |

> [!WARNING]
> Do not delete these objects manually, and do not accept their deletion through abapGit. Existing locally generated `SMIM` and `SUSH` objects must be preserved.

Repeated pulls are not necessary merely to reconcile differences for these object types; the differences can remain visible after a successful update and can be ignored. Treat any other repository differences or activation errors as requiring review.

This applies only to subsequent updates, not to the initial installation. See [Updating an existing installation](installation.md#updating-an-existing-installation) for the full procedure.

## abapGit cannot establish a trusted HTTPS connection

Follow your organisation's certificate-management process and configure the required trust in transaction **STRUST**. Avoid bypassing TLS validation.

The following demonstrations walk through one example of this process. The certificate chain shown is specific to the recorded environment — verify the correct certificates and trust configuration for your SAP landscape with your IT and security team before following these steps.

<details>
<summary>▶ Watch: Recognising the GitHub SSL Connection Error (20 seconds)</summary>

![Recognising the GitHub SSL Connection Error](../assets/videos/troubleshooting/troubleshooting-github-ssl-connection-error.webp)

[Download full-quality demonstration (MP4)](../assets/videos/troubleshooting/troubleshooting-github-ssl-connection-error.mp4)

[Open dedicated demonstration page](videos/troubleshooting-github-ssl-connection-error.md)

</details>

<details>
<summary>▶ Watch: Exporting the GitHub CA Certificates from the Browser (40 seconds)</summary>

![Exporting the GitHub CA Certificates from the Browser](../assets/videos/troubleshooting/troubleshooting-export-github-ssl-certificates.webp)

[Download full-quality demonstration (MP4)](../assets/videos/troubleshooting/troubleshooting-export-github-ssl-certificates.mp4)

[Open dedicated demonstration page](videos/troubleshooting-export-github-ssl-certificates.md)

</details>

<details>
<summary>▶ Watch: Importing the Certificates into STRUST (1 minute 1 second)</summary>

![Importing the Certificates into STRUST](../assets/videos/troubleshooting/troubleshooting-import-ssl-certificates-in-strust.webp)

[Download full-quality demonstration (MP4)](../assets/videos/troubleshooting/troubleshooting-import-ssl-certificates-in-strust.mp4)

[Open dedicated demonstration page](videos/troubleshooting-import-ssl-certificates-in-strust.md)

</details>

## CRA background analysis cannot run

Background mode is experimental and documented only as tested on **S/4HANA 2023** with properly configured **bgPF**, **bgRFC**, an active BGPF inbound destination and `BGMC_DEFAULT`. Use **Standard** mode if prerequisites are not in place.

## Reference-data import shows errors

Open **Import History → View Logs** and inspect records for unsupported or unrecognised values. Confirm that the Excel file is from the intended source: SAP Note **3523238** for capability mappings, or Joule Admin Center for visibility conditions.

## 🔍 Useful diagnostic sequence

1. Is the **Joule plug-in initialised** in the FLP?
2. Is the **capability** available and healthy?
3. Which **scenario** has a warning or critical status?
4. Which **OData or IBN requirement** is inactive or unauthorised?
5. Does TMA/APIA show a **suitable narrowly scoped role**?
6. Does **Resolve Errors** provide the expected next steps?
7. After the administrator completes the changes, does refresh show the expected status?

## Example: saved role recommendations in Resolve Errors

![Resolve Errors guidance listing missing authorisations for an OData service and IBN target with saved business/composite role recommendations](../assets/images/resolve-errors.png)

In this example, both prerequisites are active, but the current user lacks the necessary authorisations. The saved recommendations identify candidate business and composite roles; a qualified administrator must validate and assign roles through the normal change process.

[← Documentation index](README.md)
