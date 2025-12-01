module sui_hunt::registry {
    use std::string::{Self, String};
    use std::vector;
    use sui::event;
    use sui::object::{Self, UID, ID};
    use sui::clock::Clock;
    use sui::tx_context::{Self, TxContext};
    use sui::transfer;

    // Errors
    const ENotSubmitter: u64 = 0;

    // Structs
    public struct Product has key, store {
        id: UID,
        name: String,
        tagline: String,
        description: String,
        category: String,
        website_url: String,
        twitter: String,
        logo_blob_id: String, // Walrus Blob ID
        screenshots: vector<String>, // Vector of Walrus Blob IDs for screenshots
        package_id: Option<ID>, // The on-chain package ID of the dApp (Optional)
        submitter: address,
        created_at: u64,
    }

    // Events
    public struct ProductCreated has copy, drop {
        product_id: ID,
        name: String,
        package_id: Option<ID>,
        submitter: address,
    }

    public struct ProductUpdated has copy, drop {
        product_id: ID,
        name: String,
    }

    // Functions
    public fun create_product(
        name: vector<u8>,
        tagline: vector<u8>,
        description: vector<u8>,
        category: vector<u8>,
        website_url: vector<u8>,
        twitter: vector<u8>,
        logo_blob_id: vector<u8>,
        screenshots: vector<vector<u8>>,
        package_id: Option<ID>,
        clock: &Clock,
        ctx: &mut TxContext
    ) {
        let sender = tx_context::sender(ctx);
        let id = object::new(ctx);
        let product_id = object::uid_to_inner(&id);

        let mut screenshots_str = vector::empty<String>();
        let mut i = 0;
        let len = vector::length(&screenshots);
        while (i < len) {
            let s = vector::borrow(&screenshots, i);
            vector::push_back(&mut screenshots_str, string::utf8(*s));
            i = i + 1;
        };

        let product = Product {
            id,
            name: string::utf8(name),
            tagline: string::utf8(tagline),
            description: string::utf8(description),
            category: string::utf8(category),
            website_url: string::utf8(website_url),
            twitter: string::utf8(twitter),
            logo_blob_id: string::utf8(logo_blob_id),
            screenshots: screenshots_str,
            package_id,
            submitter: sender,
            created_at: sui::clock::timestamp_ms(clock),
        };

        transfer::share_object(product);

        event::emit(ProductCreated {
            product_id,
            name: string::utf8(name),
            package_id,
            submitter: sender,
        });
    }

    public fun update_product(
        product: &mut Product,
        name: vector<u8>,
        tagline: vector<u8>,
        description: vector<u8>,
        category: vector<u8>,
        website_url: vector<u8>,
        twitter: vector<u8>,
        logo_blob_id: vector<u8>,
        screenshots: vector<vector<u8>>,
        ctx: &mut TxContext
    ) {
        assert!(tx_context::sender(ctx) == product.submitter, ENotSubmitter);

        let mut screenshots_str = vector::empty<String>();
        let mut i = 0;
        let len = vector::length(&screenshots);
        while (i < len) {
            let s = vector::borrow(&screenshots, i);
            vector::push_back(&mut screenshots_str, string::utf8(*s));
            i = i + 1;
        };

        product.name = string::utf8(name);
        product.tagline = string::utf8(tagline);
        product.description = string::utf8(description);
        product.category = string::utf8(category);
        product.website_url = string::utf8(website_url);
        product.twitter = string::utf8(twitter);
        product.logo_blob_id = string::utf8(logo_blob_id);
        product.screenshots = screenshots_str;

        event::emit(ProductUpdated {
            product_id: object::id(product),
            name: product.name,
        });
    }
}
