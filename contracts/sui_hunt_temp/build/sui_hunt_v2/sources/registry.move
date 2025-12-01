module sui_hunt::registry {
    use std::string::{Self, String};
    use sui::event;
    use sui::object;
    use sui::clock::Clock;
    use std::vector;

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
        screenshots: vector<String>, // Walrus Blob IDs for screenshots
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
        let sender = ctx.sender();
        let id = object::new(ctx);
        let product_id = id.to_inner();

        let mut screenshots_str = vector::empty<String>();
        let len = vector::length(&screenshots);
        let mut i = 0;
        while (i < len) {
            let s = *vector::borrow(&screenshots, i);
            vector::push_back(&mut screenshots_str, string::utf8(s));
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
            created_at: clock.timestamp_ms(),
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
        assert!(ctx.sender() == product.submitter, ENotSubmitter);

        let mut screenshots_str = vector::empty<String>();
        let len = vector::length(&screenshots);
        let mut i = 0;
        while (i < len) {
            let s = *vector::borrow(&screenshots, i);
            vector::push_back(&mut screenshots_str, string::utf8(s));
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

