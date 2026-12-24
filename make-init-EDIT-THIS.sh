sudo tee dioxide/rootfs/sbin/dioxide-init > /dev/null <<'EOF'
#!/usr/bin/guile -s
!#
(display "Dioxide Linux booting...\n")
(system* "/usr/bin/mount" "-t" "proc" "proc" "/proc")
(system* "/usr/bin/mount" "-t" "sysfs" "sys" "/sys")
(system* "/usr/bin/mount" "-t" "devtmpfs" "dev" "/dev")
(system* "/usr/bin/hostname" "dioxide")
(display "Welcome to Dioxide\n")
(let loop ()
  (let ((pid (primitive-fork)))
    (if (= pid 0)
        (execl "/bin/bash" "bash" "--login")
        (begin (waitpid pid)
               (display "Shell exited, respawning...\n")
               (loop)))))
EOF
sudo chmod +x dioxide/rootfs/sbin/dioxide-init
head dioxide/rootfs/sbin/dioxide-init