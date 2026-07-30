#[test_only]
module MyModule::project_tests {
    use std::string;
    use aptos_framework::signer;
    use aptos_framework::timestamp;
    use MyModule::SecureDoctorPatientMessaging::{Self, setup_test_environment};

    // Error codes from main module for expected failures
    const EALREADY_REGISTERED: u64 = 1;
    const ENOT_REGISTERED: u64 = 2;
    const EEMPTY_MESSAGE: u64 = 3;
    const EUNAUTHORIZED: u64 = 4;
    const EMESSAGE_NOT_FOUND: u64 = 5;

    fun setup(
        aptos_framework: &signer,
        module_owner: &signer,
        doctor: &signer,
        patient: &signer
    ) {
        timestamp::set_time_has_started_for_testing(aptos_framework);
        setup_test_environment(module_owner);
        SecureDoctorPatientMessaging::initialize_message_box(doctor, true);
        SecureDoctorPatientMessaging::initialize_message_box(patient, false);
    }

    #[test(aptos_framework = @0x1, module_owner = @MyModule, doctor = @0x123, patient = @0x456)]
    public fun test_successful_registration(
        aptos_framework: &signer,
        module_owner: &signer,
        doctor: &signer,
        patient: &signer
    ) {
        setup(aptos_framework, module_owner, doctor, patient);
        
        let doctor_addr = signer::address_of(doctor);
        let patient_addr = signer::address_of(patient);

        assert!(SecureDoctorPatientMessaging::is_registered(doctor_addr), 100);
        assert!(SecureDoctorPatientMessaging::is_doctor(doctor_addr), 101);
        
        assert!(SecureDoctorPatientMessaging::is_registered(patient_addr), 102);
        assert!(!SecureDoctorPatientMessaging::is_doctor(patient_addr), 103);
    }

    #[test(aptos_framework = @0x1, module_owner = @MyModule, doctor = @0x123)]
    #[expected_failure(abort_code = 1, location = MyModule::SecureDoctorPatientMessaging)]
    public fun test_duplicate_registration_failure(
        aptos_framework: &signer,
        module_owner: &signer,
        doctor: &signer
    ) {
        timestamp::set_time_has_started_for_testing(aptos_framework);
        setup_test_environment(module_owner);
        
        SecureDoctorPatientMessaging::initialize_message_box(doctor, true);
        // This should fail
        SecureDoctorPatientMessaging::initialize_message_box(doctor, true);
    }

    #[test(aptos_framework = @0x1, module_owner = @MyModule, doctor = @0x123, patient = @0x456)]
    public fun test_successful_message_sending(
        aptos_framework: &signer,
        module_owner: &signer,
        doctor: &signer,
        patient: &signer
    ) {
        setup(aptos_framework, module_owner, doctor, patient);
        
        let doctor_addr = signer::address_of(doctor);
        let patient_addr = signer::address_of(patient);

        SecureDoctorPatientMessaging::send_message(
            doctor,
            patient_addr,
            string::utf8(b"encrypted_hello")
        );

        assert!(SecureDoctorPatientMessaging::get_message_count(doctor_addr) == 1, 104);
        assert!(SecureDoctorPatientMessaging::get_message_count(patient_addr) == 1, 105);
    }

    #[test(aptos_framework = @0x1, module_owner = @MyModule, unregistered = @0x999, patient = @0x456)]
    #[expected_failure(abort_code = 2, location = MyModule::SecureDoctorPatientMessaging)]
    public fun test_sending_from_unregistered_user_failure(
        aptos_framework: &signer,
        module_owner: &signer,
        unregistered: &signer,
        patient: &signer
    ) {
        timestamp::set_time_has_started_for_testing(aptos_framework);
        setup_test_environment(module_owner);
        SecureDoctorPatientMessaging::initialize_message_box(patient, false);
        
        let patient_addr = signer::address_of(patient);

        SecureDoctorPatientMessaging::send_message(
            unregistered,
            patient_addr,
            string::utf8(b"hello")
        );
    }

    #[test(aptos_framework = @0x1, module_owner = @MyModule, doctor = @0x123, unregistered = @0x999)]
    #[expected_failure(abort_code = 2, location = MyModule::SecureDoctorPatientMessaging)]
    public fun test_sending_to_unregistered_recipient_failure(
        aptos_framework: &signer,
        module_owner: &signer,
        doctor: &signer,
        unregistered: &signer
    ) {
        timestamp::set_time_has_started_for_testing(aptos_framework);
        setup_test_environment(module_owner);
        SecureDoctorPatientMessaging::initialize_message_box(doctor, true);
        
        let unregistered_addr = signer::address_of(unregistered);

        SecureDoctorPatientMessaging::send_message(
            doctor,
            unregistered_addr,
            string::utf8(b"hello")
        );
    }

    #[test(aptos_framework = @0x1, module_owner = @MyModule, doctor = @0x123, patient = @0x456)]
    #[expected_failure(abort_code = 3, location = MyModule::SecureDoctorPatientMessaging)]
    public fun test_empty_message_failure(
        aptos_framework: &signer,
        module_owner: &signer,
        doctor: &signer,
        patient: &signer
    ) {
        setup(aptos_framework, module_owner, doctor, patient);
        
        let patient_addr = signer::address_of(patient);

        SecureDoctorPatientMessaging::send_message(
            doctor,
            patient_addr,
            string::utf8(b"") // Empty message
        );
    }

    #[test(aptos_framework = @0x1, module_owner = @MyModule, doctor = @0x123, patient = @0x456)]
    public fun test_successful_mark_as_read(
        aptos_framework: &signer,
        module_owner: &signer,
        doctor: &signer,
        patient: &signer
    ) {
        setup(aptos_framework, module_owner, doctor, patient);
        
        let patient_addr = signer::address_of(patient);

        SecureDoctorPatientMessaging::send_message(
            doctor,
            patient_addr,
            string::utf8(b"encrypted_hello")
        );

        // The first message has ID 1 because count starts at 0 and is incremented
        SecureDoctorPatientMessaging::mark_message_as_read(patient, 1);
        
        // If it reaches here without aborting, it successfully found and marked it
    }

    #[test(aptos_framework = @0x1, module_owner = @MyModule, doctor = @0x123, patient = @0x456)]
    #[expected_failure(abort_code = 4, location = MyModule::SecureDoctorPatientMessaging)]
    public fun test_unauthorized_mark_as_read_failure(
        aptos_framework: &signer,
        module_owner: &signer,
        doctor: &signer,
        patient: &signer
    ) {
        setup(aptos_framework, module_owner, doctor, patient);
        
        let patient_addr = signer::address_of(patient);

        SecureDoctorPatientMessaging::send_message(
            doctor,
            patient_addr,
            string::utf8(b"encrypted_hello")
        );

        // Doctor tries to mark the patient's received message as read in doctor's own box?
        // Wait, the message is stored in both boxes.
        // If doctor looks in doctor's box for msg ID 1, they will find it.
        // But the recipient of msg ID 1 is patient.
        // So checking msg.recipient == user_addr will fail for the doctor.
        SecureDoctorPatientMessaging::mark_message_as_read(doctor, 1);
    }
}
