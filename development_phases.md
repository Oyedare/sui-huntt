# Development Phases: SuiHunt

Based on the [PRD](PRD.md), we will split the development into 4 distinct phases. This ensures we build a solid foundation before adding complex logic like the usage-weighted reputation system.

## Phase 1: Foundation & Registry (Frontend MVP)
**Goal**: Build the visual shell and core registry features using mock data. Users should be able to browse products and connect their wallet.
*   **Infrastructure**:
    *   Initialize Next.js/Vite project with Tailwind CSS.
    *   Set up Sui dApp Kit (Wallet Kit).
*   **Features**:
    *   **Landing Page**: Hero section, "Featured Products" carousel.
    *   **Product Registry**: Grid/List view of products with filtering (Category, Status).
    *   **Product Detail Page**: Static layout showing metrics (TVL, Users - mocked), description, and links.
    *   **Product Submission Flow**: Frontend form for "Submit Product" (Required/Optional fields).
    *   **User Profile**: Basic view showing connected wallet/SuiNS.

## Phase 2: Smart Contracts & Core Logic
**Goal**: Move from mock data to on-chain state. Users can submit products and reviews (basic) to the blockchain.
*   **Smart Contracts (Sui Move)**:
    *   `Registry` module: Store product metadata (Name, URL, Category, etc.).
    *   `Reputation` module: Basic `submit_review` function (Rating, Comment).
*   **Integration**:
    *   Connect "Submit Product" form to `Registry` contract.
    *   Fetch product list from on-chain data.
    *   Implement "Write Review" transaction integration.

## Phase 3: The "Proof of Usage" Engine
**Goal**: Implement the core differentiator—weighted reviews based on on-chain usage.
*   **Backend / Indexer**:
    *   Design the "Usage Oracle" or Indexer strategy (to verify user interaction with other dApps).
    *   Implement the logic to calculate "Usage Score" based on transaction history.
*   **Smart Contract Updates**:
    *   Update `submit_review` to accept a "Usage Proof" or verify via the Indexer.
    *   Implement logic to flag "Low Weight" vs "High Weight" reviews.
    *   Implement `vote_review` function (Upvote/Downvote) and logic to adjust review weight based on net votes.
*   **Frontend Updates**:
    *   Display "Usage Score" badges on reviews.
    *   Visual distinction for Low vs High weighted reviews.

## Phase 4: Identity, Polish & Launch
**Goal**: Enhance user experience with Identity features and deploy to production.
*   **Identity**:
    *   **ZKLogin**: Implement Google login alternative.
    *   **Avatar Generation**: Generate unique avatars for new users based on their address.
    *   **SuiNS**: Full resolution of names throughout the UI.
*   **Polish**:
    *   Animations, Transitions, and "Wow" factor styling.
    *   Mobile responsiveness check.
*   **Deployment**:
    *   Deploy Frontend to **Walrus** (or Vercel/Netlify for initial stability).
    *   Mainnet Contract Deployment.