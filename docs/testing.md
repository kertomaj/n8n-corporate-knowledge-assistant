# Demo observations and repeatable checks

Original manual timings in seconds were 7, 4, 4, 6 and 11. Mean 6.4, median 6. Five samples cannot establish a service guarantee.

Run these checks in an isolated environment after configuring the templates.

| Action | Expected result |
| --- | --- |
| Ask about annual leave, then ask how early to apply | The sample policy supplies the number and deadline when both are present, with a source link |
| Run indexing again without edits | Unchanged documents skip embedding |
| Change the allowance and reindex | The new allowance replaces the previous answer |
| Simulate a missing listing and 404 in a test copy | File becomes inactive, vectors remain and the old answer is unavailable |
| Restore access and reindex | Current policy can be retrieved again |
| Trash a disposable test document and sync | Its points disappear and answers stop citing it |
| Change the revision during generation | The requesting chat receives a retry notice |
| Trigger a controlled failure after lock acquisition in a scheduled test run | Check the operator alert and verify lock removal independently |
| Ask from an unregistered account | Access is denied |

The source demo was tested by the author. Re-run these checks after import, particularly the changed warning recipient and reconstructed database setup.
