 VesselPass  Unified Compliance Credentials and Inspection Status

VesselPass is a Stacks smart contract that provides decentralized compliance credentials and inspection status management for port authority clearance operations. It enables seamless, transparent, and immutable tracking of vessel authorization, compliance scores, and complete audit trails.

 Features

 Vessel Registration: Register vessels with credentials, registration numbers, and expiry dates
 Port Authority Management: Onboard and manage multiple port authorities with jurisdiction tracking
 Inspection Workflow: Multistage inspection process with status tracking (pending → passed/failed → cleared)
 Compliance Scoring: Realtime compliance score updates based on inspection results
 Audit Trail: Complete immutable audit trail of all inspections, inspectors, and timestamps
 Authorization Control: Grant, verify, and revoke vessel port entry authorization
 RoleBased Access: Only authorized port authorities can submit inspections and issue clearances

 Smart Contract Architecture

 Data Structures

 vessels: Core vessel records with owner, compliance data, and authorization status
 portauthorities: Port authority registry with jurisdiction information
 inspectionrecords: Immutable audit trail of all inspections with inspector metadata

 Inspection Status Codes

 0  PENDING: Initial inspection state
 1  PASSED: Vessel passed inspection requirements
 2  FAILED: Vessel failed inspection
 3  CLEARED: Vessel cleared for port entry

 Core Functions

 Administrative Functions

 registerauthority(authority, name, jurisdiction)  Register a new port authority
 registervessel(vesselid, name, registrationnumber, credentialsexpiry)  Register a new vessel

 Operational Functions

 submitinspection(vesselid, inspector, status, notes, compliancescore)  Submit inspection report and update vessel status
 clearvessel(vesselid)  Issue clearance for port entry (authorization granted)
 revokeauthorization(vesselid)  Revoke vessel authorization

 Query Functions

 getvessel(vesselid)  Retrieve complete vessel details
 isvesselauthorized(vesselid)  Check if vessel is authorized for port entry
 getcompliancescore(vesselid)  Get current compliance score
 getinspectionrecord(vesselid, recordid)  Retrieve specific inspection record
 getauthority(authority)  Get port authority information

 Error Codes

 401  Not authorized to perform action
 404  Vessel or authority not found
 400  Invalid inspection status
 409  Duplicate vessel registration

 Deployment

1. Deploy to Stacks network
2. Initialize port authorities
3. Register vessels
4. Submit inspections and issue clearances

 Testing

Run clarinet check to verify contract syntax and types:
bash
clarinet check


 📄 License

This project is licensed under the MIT License  see the (LICENSE) file for details.

 🛠️ Support

 Documentation
 [Stacks Documentation](https://docs.stacks.co/)
 [Clarity Language Reference](https://docs.stacks.co/clarity/)