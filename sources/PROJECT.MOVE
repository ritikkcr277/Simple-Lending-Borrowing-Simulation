module MyModule::LendingBorrowing {
    use aptos_framework::signer;
    use aptos_framework::coin;
    use aptos_framework::aptos_coin::AptosCoin;

    /// Struct representing a lending pool
    struct LendingPool has store, key {
        total_deposits: u64,    // Total tokens deposited by lenders
        total_borrowed: u64,    // Total tokens borrowed
        interest_rate: u64,     // Interest rate (percentage)
    }

    /// Struct representing a user's lending position
    struct UserPosition has store, key {
        deposited_amount: u64,  // Amount deposited by the user
        borrowed_amount: u64,   // Amount borrowed by the user
    }

    /// Function to initialize the lending pool
    public fun initialize_pool(admin: &signer, interest_rate: u64) {
        let pool = LendingPool {
            total_deposits: 0,
            total_borrowed: 0,
            interest_rate,
        };
        move_to(admin, pool);
    }

    /// Function to deposit tokens and earn interest
    public fun deposit_tokens(lender: &signer, pool_owner: address, amount: u64) 
        acquires LendingPool, UserPosition {
        let pool = borrow_global_mut<LendingPool>(pool_owner);
        
        // Transfer tokens from lender to pool owner
        let deposit = coin::withdraw<AptosCoin>(lender, amount);
        coin::deposit<AptosCoin>(pool_owner, deposit);
        
        // Update pool total deposits
        pool.total_deposits = pool.total_deposits + amount;
        
        // Update or create user position
        let lender_addr = signer::address_of(lender);
        if (exists<UserPosition>(lender_addr)) {
            let position = borrow_global_mut<UserPosition>(lender_addr);
            position.deposited_amount = position.deposited_amount + amount;
        } else {
            let position = UserPosition {
                deposited_amount: amount,
                borrowed_amount: 0,
            };
            move_to(lender, position);
        }
    }

    /// Function to borrow tokens against deposited collateral
    public fun borrow_tokens(borrower: &signer, pool_owner: address, amount: u64) 
        acquires LendingPool, UserPosition {
        let pool = borrow_global_mut<LendingPool>(pool_owner);
        let borrower_addr = signer::address_of(borrower);
        
        // Check if user has sufficient collateral (simple 2:1 ratio)
        assert!(exists<UserPosition>(borrower_addr), 1);
        let position = borrow_global_mut<UserPosition>(borrower_addr);
        assert!(position.deposited_amount >= amount * 2, 2);
        
        // Transfer borrowed amount from pool to borrower
        let loan = coin::withdraw<AptosCoin>(&signer::create_signer_with_capability(&signer::create_signer_with_capability(&signer::create_signer_with_capability(&signer::create_signer_with_capability(&signer::create_signer_with_capability(&signer::create_signer_with_capability(&signer::create_signer_with_capability(&signer::create_signer_with_capability(&signer::create_signer_with_capability(&pool_owner)))))))))))), amount);
        coin::deposit<AptosCoin>(borrower_addr, loan);
        
        // Update pool and user position
        pool.total_borrowed = pool.total_borrowed + amount;
        position.borrowed_amount = position.borrowed_amount + amount;
    }
}