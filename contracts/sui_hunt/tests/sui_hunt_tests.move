#[test_only]
module sui_hunt::sui_hunt_tests {
    use sui::test_scenario;
    use sui::clock;
    use sui_hunt::registry::{Self, Product};
    use sui_hunt::reputation::{Self, Review};

    // Test Addresses
    const ADMIN: address = @0xAD;
    const USER1: address = @0xB0B;
    const USER2: address = @0xCAFE;

    #[test]
    fun test_create_product() {
        let mut scenario = test_scenario::begin(ADMIN);
        let clock = clock::create_for_testing(test_scenario::ctx(&mut scenario));

        // Create Product
        test_scenario::next_tx(&mut scenario, ADMIN);
        {
            registry::create_product(
                b"SuiSwap",
                b"Best DEX",
                b"Description",
                b"DeFi",
                b"https://suiswap.app",
                b"@suiswap",
                b"blob_id_123",
                &clock,
                test_scenario::ctx(&mut scenario)
            );
        };

        // Verify Product
        test_scenario::next_tx(&mut scenario, ADMIN);
        {
            let product = test_scenario::take_shared<Product>(&scenario);
            // Add assertions here if getters were available, for now just checking existence
            test_scenario::return_shared(product);
        };

        clock::destroy_for_testing(clock);
        test_scenario::end(scenario);
    }

    #[test]
    fun test_submit_review() {
        let mut scenario = test_scenario::begin(ADMIN);
        let clock = clock::create_for_testing(test_scenario::ctx(&mut scenario));

        // Create Product first
        test_scenario::next_tx(&mut scenario, ADMIN);
        {
            registry::create_product(
                b"SuiSwap",
                b"Best DEX",
                b"Description",
                b"DeFi",
                b"https://suiswap.app",
                b"@suiswap",
                b"blob_id_123",
                &clock,
                test_scenario::ctx(&mut scenario)
            );
        };

        // Submit Review as USER1
        test_scenario::next_tx(&mut scenario, USER1);
        {
            let product = test_scenario::take_shared<Product>(&scenario);
            reputation::submit_review(
                &product,
                5,
                b"Great app!",
                85, // Usage Score
                test_scenario::ctx(&mut scenario)
            );
            test_scenario::return_shared(product);
        };

        // Verify Review
        test_scenario::next_tx(&mut scenario, USER1);
        {
            let review = test_scenario::take_shared<Review>(&scenario);
            // Assertions...
            test_scenario::return_shared(review);
        };

        clock::destroy_for_testing(clock);
        test_scenario::end(scenario);
    }

    #[test]
    fun test_vote_review() {
        let mut scenario = test_scenario::begin(ADMIN);
        let clock = clock::create_for_testing(test_scenario::ctx(&mut scenario));

        // Setup: Create Product & Review
        test_scenario::next_tx(&mut scenario, ADMIN);
        registry::create_product(b"App", b"Tag", b"Desc", b"Cat", b"URL", b"Tw", b"Blob", &clock, test_scenario::ctx(&mut scenario));
        
        test_scenario::next_tx(&mut scenario, USER1);
        {
            let product = test_scenario::take_shared<Product>(&scenario);
            reputation::submit_review(&product, 5, b"Comment", 50, test_scenario::ctx(&mut scenario));
            test_scenario::return_shared(product);
        };

        // Vote as USER2
        test_scenario::next_tx(&mut scenario, USER2);
        {
            let mut review = test_scenario::take_shared<Review>(&scenario);
            reputation::vote_review(&mut review, true, test_scenario::ctx(&mut scenario)); // Upvote
            test_scenario::return_shared(review);
        };

        clock::destroy_for_testing(clock);
        test_scenario::end(scenario);
    }
}
