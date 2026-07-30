module MyModule::SecureDoctorPatientMessaging {
    use aptos_framework::signer;
    use std::string::String;
    use std::vector;
    use aptos_framework::timestamp;
    use aptos_framework::event;

    // Error codes
    const EALREADY_REGISTERED: u64 = 1;
    const ENOT_REGISTERED: u64 = 2;
    const EEMPTY_MESSAGE: u64 = 3;
    const EUNAUTHORIZED: u64 = 4;
    const EMESSAGE_NOT_FOUND: u64 = 5;

    /// Struct representing a secure message between doctor and patient
    struct Message has store, copy, drop {
        id: u64,                   // Unique message ID
        sender: address,           // Address of message sender
        recipient: address,        // Address of message recipient  
        ciphertext: String,        // Encrypted message content
        timestamp: u64,            // Message timestamp
        is_read: bool,             // Message read status
    }

    /// Struct to store all messages for a user (doctor or patient)
    struct MessageBox has key {
        messages: vector<Message>, // Vector of all messages
        is_doctor: bool,           // Flag to identify if user is doctor
    }

    /// Global counter for assigning unique message IDs
    struct MessageCounter has key {
        count: u64,
    }

    #[event]
    struct MessageSentEvent has drop, store {
        message_id: u64,
        sender: address,
        recipient: address,
        timestamp: u64,
    }

    #[event]
    struct MessageReadEvent has drop, store {
        message_id: u64,
        recipient: address,
        timestamp: u64,
    }

    /// Initialize module, creates the MessageCounter
    fun init_module(account: &signer) {
        move_to(account, MessageCounter { count: 0 });
    }

    /// Function to initialize a message box for doctor or patient
    public entry fun initialize_message_box(user: &signer, is_doctor: bool) {
        let user_addr = signer::address_of(user);
        assert!(!exists<MessageBox>(user_addr), EALREADY_REGISTERED);
        
        let message_box = MessageBox {
            messages: vector::empty<Message>(),
            is_doctor,
        };
        move_to(user, message_box);
    }

    /// Function to send a secure message between doctor and patient
    public entry fun send_message(
        sender: &signer, 
        recipient_addr: address, 
        ciphertext: String
    ) acquires MessageBox, MessageCounter {
        let sender_addr = signer::address_of(sender);
        
        assert!(exists<MessageBox>(sender_addr), ENOT_REGISTERED);
        assert!(exists<MessageBox>(recipient_addr), ENOT_REGISTERED);
        assert!(std::string::length(&ciphertext) > 0, EEMPTY_MESSAGE);

        let counter = borrow_global_mut<MessageCounter>(@MyModule);
        counter.count = counter.count + 1;
        let message_id = counter.count;

        let now = timestamp::now_microseconds();

        let new_message = Message {
            id: message_id,
            sender: sender_addr,
            recipient: recipient_addr,
            ciphertext,
            timestamp: now,
            is_read: false,
        };

        // Add message to sender's message box
        let sender_box = borrow_global_mut<MessageBox>(sender_addr);
        vector::push_back(&mut sender_box.messages, new_message);

        // Add message to recipient's message box  
        if (sender_addr != recipient_addr) {
            let recipient_box = borrow_global_mut<MessageBox>(recipient_addr);
            vector::push_back(&mut recipient_box.messages, new_message);
        };

        event::emit(MessageSentEvent {
            message_id,
            sender: sender_addr,
            recipient: recipient_addr,
            timestamp: now,
        });
    }

    /// Function to mark a received message as read
    public entry fun mark_message_as_read(
        user: &signer,
        message_id: u64
    ) acquires MessageBox {
        let user_addr = signer::address_of(user);
        assert!(exists<MessageBox>(user_addr), ENOT_REGISTERED);

        let user_box = borrow_global_mut<MessageBox>(user_addr);
        let messages = &mut user_box.messages;
        let len = vector::length(messages);
        let i = 0;
        let found = false;

        while (i < len) {
            let msg = vector::borrow_mut(messages, i);
            if (msg.id == message_id) {
                assert!(msg.recipient == user_addr, EUNAUTHORIZED);
                msg.is_read = true;
                found = true;
                
                event::emit(MessageReadEvent {
                    message_id,
                    recipient: user_addr,
                    timestamp: timestamp::now_microseconds(),
                });
                break
            };
            i = i + 1;
        };

        assert!(found, EMESSAGE_NOT_FOUND);
    }

    #[view]
    public fun is_registered(user_addr: address): bool {
        exists<MessageBox>(user_addr)
    }

    #[view]
    public fun is_doctor(user_addr: address): bool acquires MessageBox {
        assert!(exists<MessageBox>(user_addr), ENOT_REGISTERED);
        let box = borrow_global<MessageBox>(user_addr);
        box.is_doctor
    }

    #[view]
    public fun get_message_count(user_addr: address): u64 acquires MessageBox {
        assert!(exists<MessageBox>(user_addr), ENOT_REGISTERED);
        let box = borrow_global<MessageBox>(user_addr);
        vector::length(&box.messages)
    }

    #[test_only]
    public fun setup_test_environment(account: &signer) {
        init_module(account);
    }
}