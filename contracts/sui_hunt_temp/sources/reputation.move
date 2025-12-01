module sui_hunt::reputation {
    use std::string::{Self, String};
    use sui::event;
    use sui::object;
    use sui::table::{Self, Table};
    use sui_hunt::registry::{Product};

    use sui::ed25519;
    use sui::address;
    use sui::bcs;

    // Errors
    const EInvalidRating: u64 = 0;
    const EAlreadyVoted: u64 = 1;
    const EInvalidSignature: u64 = 2;

    // Constants
    // Hardcoded Oracle Public Key (32 bytes) - Replace with actual key for production
    const ORACLE_PUBLIC_KEY: vector<u8> = x"8a88e3dd7409f195fd52db2d3cba5d72ca6f093172338ef953461df3087d9752";

    // Structs
    public struct Review has key, store {
        id: UID,
        product_id: ID,
        reviewer: address,
        rating: u8,
        comment: String,
        usage_score: u64,
        is_verified: bool,
        votes: u64, // Net positive votes (simplified)
        voters: Table<address, bool>, // Track who voted to prevent double voting
    }

    // Events
    public struct ReviewSubmitted has copy, drop {
        review_id: ID,
        product_id: ID,
        reviewer: address,
        rating: u8,
        usage_score: u64,
    }

    public struct ReviewVoted has copy, drop {
        review_id: ID,
        voter: address,
        is_upvote: bool,
    }

    // Functions
    public fun submit_review(
        product: &Product,
        rating: u8,
        comment: vector<u8>,
        usage_score: u64,
        timestamp_ms: u64,
        signature: vector<u8>,
        ctx: &mut TxContext
    ) {
        assert!(rating >= 1 && rating <= 5, EInvalidRating);

        let sender = ctx.sender();
        let id = object::new(ctx);
        let review_id = id.to_inner();
        let product_id = object::id(product);

        // Verify Signature if usage_score > 0
        // Message: user_address (32) + usage_score (8) + timestamp (8)
        let is_verified = if (usage_score > 0) {
            let mut msg = vector::empty<u8>();
            vector::append(&mut msg, address::to_bytes(sender));
            vector::append(&mut msg, bcs::to_bytes(&usage_score));
            vector::append(&mut msg, bcs::to_bytes(&timestamp_ms));

            assert!(ed25519::ed25519_verify(&signature, &ORACLE_PUBLIC_KEY, &msg), EInvalidSignature);
            true
        } else {
            false
        };

        let review = Review {
            id,
            product_id,
            reviewer: sender,
            rating,
            comment: string::utf8(comment),
            usage_score,
            is_verified,
            votes: 0,
            voters: table::new(ctx),
        };

        transfer::share_object(review);

        event::emit(ReviewSubmitted {
            review_id,
            product_id,
            reviewer: sender,
            rating,
            usage_score,
        });
    }

    public fun vote_review(
        review: &mut Review,
        is_upvote: bool,
        ctx: &mut TxContext
    ) {
        let sender = ctx.sender();
        assert!(!review.voters.contains(sender), EAlreadyVoted);

        review.voters.add(sender, true);

        if (is_upvote) {
            review.votes = review.votes + 1;
            // Dynamic Weighting: If community strongly supports a review, verify it
            if (review.votes >= 10 && !review.is_verified) {
                review.is_verified = true;
            };
        } else {
            // Simple logic: downvotes decrease count, but clamp at 0 for u64
            if (review.votes > 0) {
                review.votes = review.votes - 1;
            };
        };

        event::emit(ReviewVoted {
            review_id: object::id(review),
            voter: sender,
            is_upvote,
        });
    }
}
