class packet_base_sequence extends uvm_sequence #(packet_write_item);
  `uvm_object_utils(packet_base_sequence)

  int unsigned packet_count = 10;
  int unsigned packets_sent;

  function new(string name = "packet_base_sequence");
    super.new(name);
  endfunction

  // Send one complete logical packet as accepted write beats.
  task send_packet(packet_item packet);
    packet_write_item beat;

    if (packet == null)
      `uvm_fatal("NULL_PACKET", "Cannot send a null packet")
    if (packet.payload.size() == 0)
      `uvm_fatal("EMPTY_PACKET", "Cannot send an empty packet")

    foreach (packet.payload[i]) begin
      beat = packet_write_item::type_id::create($sformatf("beat_%0d", i));
      
      start_item(beat); // 1. Request access to the sequencer
      
      // 2. Late Randomization: apply constraints right before sending
      // This allows unconstrained variables (like delays) to be randomized 
      // while strictly forcing the protocol data we need.
      if (!beat.randomize() with {
            sop   == (i == 0);
            eop   == (i == packet.payload.size() - 1);
            valid == 1'b1;
            wr_en == 1'b1;
            data  == packet.payload[i];
          }) begin
        `uvm_fatal("RANDOMIZE", "Could not randomize write beat")
      end
      
      finish_item(beat); // 3. Push the finalized item to the driver
    end

    packets_sent++;
    send_idle_cycles(1);
  endtask

  // Create and randomize packet data, then serialize it into write beats.
  task send_random_packet(string item_name = "packet");
    packet_item packet;

    packet = packet_item::type_id::create(item_name);
    // Note: packet_item is a high-level container, NOT the transaction sent 
    // to the driver. Therefore, start_item/finish_item are not used here.
    if (!packet.randomize())
      `uvm_fatal("RANDOMIZE", "Could not randomize packet item")
    send_packet(packet);
  endtask

  task send_idle_cycles(int unsigned cycles = 1);
    packet_write_item idle;

    repeat (cycles) begin
      idle = packet_write_item::type_id::create("idle");
      start_item(idle);
      if (!idle.randomize() with {
            valid == 1'b0;
            wr_en == 1'b0;
            sop   == 1'b0;
            eop   == 1'b0;
          })
        `uvm_fatal("RANDOMIZE", "Could not randomize idle write item")
      finish_item(idle);
    end
  endtask
endclass
