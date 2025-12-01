# Product Requirements Document: Sui Product Registry (SuiHunt)

## 1. Executive Summary
**SuiHunt** (working title) is a decentralized application (dApp) designed to be the premier discovery and reputation platform for the Sui ecosystem. Similar to DappRadar or Product Hunt, it serves as a registry where users can discover products built on Sui. The core differentiator is its **Usage-Weighted Reputation System**, which ensures that reviews and ratings carry weight proportional to the user's actual on-chain interaction with the product. This creates a trustless and meritocratic feedback loop, filtering out sybil attacks and low-quality reviews.

## 2. Problem Statement
*   **Discovery**: It is difficult for users to find high-quality, verified projects on the Sui network.
*   **Trust**: Existing review platforms suffer from fake reviews and bot activity. Users cannot verify if a reviewer has actually used the product they are rating.
*   **Identity**: Wallet addresses are impersonal, making social interaction and reputation building difficult.

## 3. Goals & Objectives
*   Create a comprehensive registry of Sui ecosystem products.
*   Implement a "Proof of Usage" mechanism to weight user reviews.
*   Provide transparent product metrics (TVL, Users, Transaction Volume).
*   Foster a community-driven reputation system leveraging SuiNS and ZKLogin.
*   Ensure a premium, high-performance UI/UX.

## 4. Key Features

### 4.1 Product Discovery & Registry
*   **Product Listing**: Display a curated or community-submitted list of Sui dApps/products.
*   **Metrics Dashboard**: For each product, show real-time or indexed metrics:
    *   Total Value Locked (TVL)
    *   Active Users (DAU/MAU)
    *   Transaction Volume
    *   Date Created / Age
*   **Categorization & Search**: Filter by category (DeFi, NFT, Gaming, Tooling), status, and popularity.
*   **Product Submission**: Users can submit their product to be listed on the platform.
    *   **Required Fields**:
        *   Dapp Name
        *   Tagline
        *   Description
        *   Category
        *   Website URL
        *   Twitter Handle
        *   Logo
    *   **Optional Fields**:
        *   Discord
        *   Github

### 4.2 Usage-Weighted Reputation System (The "Catch")
*   **Proof of Usage**: The smart contract (Sui Move) will verify a user's on-chain history with a specific product's contracts.
*   **Reputation Weighting**:
    *   Users must meet a minimum interaction threshold (e.g., transaction count, volume) to leave a *weighted* review.
    *   **Low-Weighted Reviews**: Users who do not meet the threshold can still submit a review, but it will be flagged as "Low Weight" or "Unverified" to distinguish it from verified usage reviews.
    *   **Reputation Score**: A calculated score for each review based on the intensity of usage. High usage = High influence.
    *   **Trust Indicator**: Display the reviewer's "Usage Score" alongside their review so others can gauge credibility.
*   **Review Components**:
    *   Star Rating (1-5)
    *   Written Comment
    *   Tags/Pros & Cons
    *   **Community Validation (Upvotes/Downvotes)**:
        *   Users can upvote or downvote reviews.
        *   **Dynamic Weighting**: If a "Low Weight" review receives a significant number of upvotes (threshold TBD), its weight in the overall score calculation increases. Conversely, a "High Weight" review with many downvotes loses influence. This allows the community to correct the algorithmic reputation.

### 4.3 User Identity & Profile
*   **SuiNS Integration**: Primary display name will be the user's SuiNS name (e.g., `user.sui`). If not available, fallback to truncated wallet address.
*   **ZKLogin Support**: Allow users to login via Google (Web2 friendly) using ZKLogin.
*   **Avatar Generation**: Automatically generate unique avatars for new users based on their address/ID.
*   **User Profiles**: Clickable profiles displaying:
    *   SuiNS Name / Address
    *   Avatar
    *   Reputation History (Reviews given)
    *   Aggregate "Reviewer Trust Score" (based on their overall ecosystem activity).

## 5. Technical Architecture

### 5.1 Smart Contracts (Sui Move)
*   **Registry Contract**: Stores product metadata (IDs, names, contract addresses).
*   **Reputation Contract**: Handles submission of reviews.
    *   *Logic*: `submit_review(product_id, rating, comment, proof_of_usage)`.
    *   *Verification*: The contract (or a trusted oracle/indexer feed validated on-chain) verifies the `proof_of_usage`.
    *   *Note*: Direct on-chain historical analysis can be expensive. We may need an architectural pattern where an Indexer provides a signed "Usage Certificate" that the contract verifies, or we use Sui's object model to track interaction receipts if the dApps integrate with us. *Decision: We will aim for an Indexer-assisted verification or direct on-chain check if feasible for specific standard interactions.*

### 5.2 Frontend
*   **Framework**: Next.js or React (Vite) for a responsive, premium web application.
*   **Hosting**: **Walrus** (Decentralized Storage) for hosting the frontend assets.
*   **Styling**: Custom CSS / Tailwind for a "wow" factor (Glassmorphism, dark mode, vibrant accents).

### 5.3 Infrastructure
*   **SuiNS**: Resolution of names.
*   **ZKLogin**: Authentication provider.
*   **Mvr (Move Registry)**: For managing Move packages and dependencies.
*   **Walrus**: For decentralized deployment of the UI and storage of user-uploaded assets (Logos).

## 6. User Flows

### 6.1 Onboarding
1.  User lands on homepage.
2.  Connects Wallet OR uses "Login with Google" (ZKLogin).
3.  System checks for SuiNS name.
    *   *Found*: Sets username to `name.sui`.
    *   *Not Found*: Sets username to `0x...123`.
4.  System generates a unique Avatar.
5.  User is logged in.

### 6.2 Giving a Review
1.  User navigates to a Product Page (e.g., "SuiSwap").
2.  Clicks "Write Review".
3.  System/Contract checks user's interaction history with "SuiSwap" contracts.
4.  **Scenario A (Low Usage)**: User review is marked "Unverified/Low Weight". The review is displayed but visually distinct (e.g., grayed out score or specific badge) to indicate lower reliability.
5.  **Scenario B (High Usage)**: User is allowed to review. System calculates "Usage Score" (e.g., 85/100).
6.  User submits rating and comment.
7.  Review appears on page with "Usage Score: 85" badge.

## 7. Success Metrics
*   Number of Products Listed.
*   Number of Verified Reviews (High Usage Score).
*   User Retention (Returning to check new products).
*   Accuracy of Reputation (Correlation between high usage reviews and product quality).

## 8. Future Roadmap
*   **Governance**: Token-based curation of the product list.
*   **Integration SDK**: Allow dApps to display their "SuiHunt Rating" on their own sites.
*   **Monetization**: Promoted listings (transparently marked).
